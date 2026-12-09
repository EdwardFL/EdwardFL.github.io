---
title: Introduction to Software Architecture
lesson_id: introduction-to-software-architecture
module: architecture
order: 10
summary: Compare deployment styles, trace distributed interactions and decide whether Atlas Commerce should extract its first service.
concepts: [monolith, modular monolith, microservices, distributed monolith, coupling, cohesion, service boundaries, eventual consistency, Strangler Fig, Atlas Commerce]
prerequisites: []
objectives:
  - Distinguish application structure, deployment boundaries and business ownership.
  - Trace a request and an event through Atlas Commerce and explain what can fail at each boundary.
  - Assign responsibilities to Java, Spring Boot, Camel, Kafka, Docker, Kubernetes and Jenkins.
  - Make and defend an incremental migration decision with measurable success and rollback conditions.
reviewed_on: 2026-12-09
versions: [Java 25]
mermaid: true
---

{% include handbook/lesson-start.html %}

This lesson requires no installation or coding. We assume familiarity with an HTTP request, a database write and a deployable application.

**Atlas Commerce** is a fictional enterprise integration company. **Order Processing** accepts orders and owns their status. **Inventory Management** tracks sellable stock and owns reservations. **ERP Integration** translates and reconciles records exchanged with an external ERP. **Customer Notifications** decides what to send and records delivery attempts. The company must prevent overselling and avoid notifying customers twice, even when the ERP or notification provider is slow.

## 1. Architecture fundamentals

Architecture describes how the major parts of a system are organized, how they cooperate and which constraints they must respect. It helps teams predict behavior when a part changes, becomes busy or fails. A component has a responsibility, such as reserving stock. A relationship expresses a dependency, such as Orders calling Inventory for a reservation. A constraint narrows the available choices. For example, the ERP might accept updates only in batches, and every order must be traceable end to end.

Architecture and software design both involve trade-offs. Choosing an internal collection for a reservation calculator is usually a localized design decision. Requiring every order to wait for the ERP affects latency, availability and multiple teams, so it is an architectural decision. A small choice becomes architectural when its consequences are widespread or hard to reverse.

**Cohesion** describes how closely a component's responsibilities belong together. Stock counts and reservations share an invariant: available stock cannot go below zero. Keeping the two together makes the rule easier to enforce. **Coupling** describes what one component must know or coordinate with another to work. A documented reservation contract is an explicit dependency. Reading Inventory's private tables introduces schema and release coupling. Waiting for Inventory on every order introduces temporal coupling even if the contract is clean.

Quality attributes make architectural goals observable. For Atlas Commerce, a hypothetical target is to accept or reject 95% of orders within 300 ms during a sale and deliver 99% of confirmations within two minutes. Separately, a five-minute ERP outage must preserve accepted orders for reconciliation. The latency, delivery and recovery targets describe different properties. An architecture decision should explain which of them it improves, how that will be measured and what it costs.

## 2. Architectural styles

A **monolith** is delivered as one application. Functionality can still be replicated across several application instances. Within a process, method calls avoid network round trips. Orders and Inventory can share a local database transaction if their data and operations use the same transaction manager and store. Shared deployment can be convenient for a small team and expensive when one capability is hot or needs a separate release cadence.

A **modular monolith** uses one deployment and explicit internal boundaries. Orders can depend on Inventory's public reservation API while Inventory owns its persistence. Cross-module dependencies can be checked in tests. Boundaries reduce change propagation while the shared process can still expose all modules to resource exhaustion or a bad deployment. Spring Modulith documents one method for expressing and validating application modules.

**Microservices** split responsibilities across independently deployable services. They communicate through versioned network APIs or messages and have operational ownership. A notification service can scale without scaling order acceptance. Those benefits depend on independent releases, clear data ownership and usable contracts. Serialization, discovery, network failures, distributed debugging and compatibility across versions increase the operational burden.

A **distributed monolith** pays those network and operating costs while preserving dependencies that force the whole system to change or fail together. Atlas Commerce would have this problem if each service had its own deployment but shared a schema and required synchronized releases. Service count gives little evidence of independence. Examine which teams can change code and schemas independently, and which dependency outages break an order.

{% include handbook/scenarios.html id="styles" %}

| Dimension | Monolith | Modular monolith | Microservices |
| --- | --- | --- | --- |
| Deployment | One application release | One release with enforceable internal boundaries | Separate releases within compatible contracts |
| Scalability | Replicate the application or move work off the hot path | Tune work by module and scale the deployment | Scale a hot service independently when its dependencies have headroom |
| Transactions | Local atomic commit when resources participate | Local commit can cross internal calls, with explicit ownership rules | Local commits plus coordination, compensation or reconciliation across owners |
| Maintainability | Straightforward while scope fits the team | Module boundaries constrain ripple effects | Teams can own change independently, with compatibility costs |
| Resilience | Shared runtime and resources enlarge the failure scope | Module-level isolation helps, with a shared process boundary | Process separation can contain failure, while call chains can propagate it |
| Operational complexity | Fewer rollout and telemetry points | Similar runtime shape with structural checks | More deployments, telemetry, contract governance and incident ownership |

## 3. Enterprise technology stack

These technologies solve problems at different layers. Atlas Commerce could use Java, Spring Boot and Camel in a modular monolith and adopt the other tools where their benefits justify the work.

- **Java 25** provides the language and standard library release used to express order rules, concurrency and I/O. The JDK includes development tools.
- **The JVM** executes Java class files. Runtime behavior such as class loading, allocation and garbage collection affects diagnosis and latency under load.
- **Spring Boot** assembles an application with dependency configuration and conventions for exposing interfaces and operational signals. An Atlas service can expose HTTP endpoints and health information through this layer.
- **Apache Camel** routes and transforms messages at integration boundaries. Atlas ERP Integration can map an order event to an ERP format, route failures for investigation and retain the original business identifier. The order acceptance policy belongs to Order Processing.
- **Apache Kafka** stores events in topic partitions and lets consumers track their positions. Separate ERP and Notification consumer groups can process the same order event independently. Ordering is partition-scoped, so Atlas must choose its partition key deliberately.
- **Docker** packages the application and runtime dependencies into an image. An image digest gives the pipeline an immutable identity to promote.
- **Kubernetes** manages deployed workloads and can replace containers, roll out revisions and route to ready workloads. Application readiness and rollout health still depend on appropriate probes and valid business behavior.
- **Jenkins** coordinates build, test and delivery steps. The pipeline can verify a release, build an image and promote the same digest after checks. It is separate from application request handling.

{% include handbook/diagram.html id="stack" %}

{% include handbook/diagram.html id="delivery" %}

A passing pipeline shows that defined checks passed. It cannot establish that the database is compatible with every older application revision. Atlas should review schema and event changes for mixed-version operation and verify its rollback conditions before traffic shifts.

## 4. Distributed systems fundamentals

A **synchronous** call makes the caller wait for a result. Orders may need an immediate stock reservation decision to accept an order. An **asynchronous** handoff allows work to continue separately, with the result observed later. Atlas can accept an order before the email provider delivers a confirmation, provided the acceptance contract makes that distinction clear.

{% include handbook/scenarios.html id="communication" %}

```mermaid
sequenceDiagram
    participant O as Order Processing
    participant D as Orders store
    participant P as Outbox publisher
    participant K as Kafka
    participant N as Customer Notifications
    O->>D: Commit order and outbox record together
    P->>D: Read pending record
    P->>K: Publish OrderAccepted
    K-->>N: Deliver order event
    N->>N: Check notification ID and record outcome
```

The sequence separates the order database commit, broker delivery and consumer work. An outbox records the intent to publish in the same local transaction as the order. The publisher can retry after interruptions, so consumers should account for duplicates. In the case where a provider accepts a send but the service fails before recording that success, a local check by itself is insufficient. Use a provider idempotency key when available or reconcile uncertain attempts before sending again.

**Boundaries and ownership.** A service boundary groups business rules and ownership. Domain-Driven Design uses a **bounded context** to make a domain model and its language explicit. Inventory owns the meaning of reserved stock. Orders can reference a reservation but should request its creation or release through Inventory's contract. Physical database separation can help enforce ownership, and separate schemas or permissions can be an interim step. A shared table with multiple writers makes ownership difficult to enforce.

**Eventual consistency.** The order can be accepted while the ERP still shows its previous state. If delivery and reconciliation continue successfully, the corresponding views converge. The UI can show “ERP sync pending” during that window. A cross-service workflow can coordinate local commits and compensating actions. For instance, cancel an order and request release of its reservation if confirmation fails under the business rules. Compensation is a new business action. An already sent message cannot be unsent.

**Scalability and resilience.** Scalability is the ability to handle more work with additional capacity. More consumers can help with notification lag if partitions and downstream limits permit parallelism. Resilience is the ability to handle disruption and recover while preserving meaningful guarantees. During a provider outage, bounded retries and deferred processing can protect Orders even if notification throughput drops.

| Failure | First evidence to check | Engineering response |
| --- | --- | --- |
| Reservation request times out | Correlation ID, deadline and stored reservation outcome | Reuse an idempotency key or query the outcome before creating another reservation |
| Kafka lag rises | Lag by partition, consumer processing time and provider rate limits | Address the limiting dependency before adding consumers |
| ERP rejects messages after deployment | Contract version, mapping decisions and rejection reasons | Quarantine invalid records, correct mapping and replay with reconciliation |
| One upstream outage saturates Orders | Connection or thread pools, timeouts and retry rates | Bound deadlines and retries, isolate resource pools, and degrade optional work |
| A consumer repeats an external action | Stable business ID, provider response and local attempt history | Deduplicate at the effective side-effect boundary and reconcile uncertain results |

## 5. Incremental migration

Atlas Commerce might extract Notifications if mass mailings saturate resources shared with Orders, or if notification changes regularly stall order releases. Measure the problem first. If the main issue is a slow query, unclear boundaries or a provider bottleneck, separate deployments may add costs without removing the cause. The modular monolith can remain a successful target.

The **Strangler Fig pattern** gradually routes a subset of work to a replacement while the existing application handles the rest. The routing seam can be an HTTP façade for requests or a routing rule for asynchronous work. During coexistence, each cohort needs a clear owner, and both implementations must agree on contracts. Data backfill, mixed versions, event replay and operational recovery all need explicit plans.

{% include handbook/scenarios.html id="migration" %}

Atlas should define failure thresholds before routing real notification work. For a hypothetical pilot, proceed only when duplicate sends stay at zero in the measured cohort and notification delay meets the agreed delivery target. Compare results with the existing path. If duplicate sends occur, stop expanding the cohort, stop or drain affected consumers, and reconcile before replay. A safe rollback identifies the source of truth for progress and which external side effects already happened.

## 6. Architectural thinking

A technology-first proposal might be “put all four capabilities on Kubernetes and Kafka.” A problem-driven proposal starts with evidence, such as “ERP timeouts consume order request capacity during sales,” then evaluates a bounded in-process queue, an outbox with a separate worker, and a standalone integration service. Each option changes durability, operational overhead and failure boundaries.

A junior engineer might correctly identify the need for a queue and sketch the successful flow. A mid-level engineer adds timeouts, retries and failure handling. A senior-level decision also names owners and business invariants, compares simpler alternatives, explains measurements and operating costs, and defines when to reverse the decision. Record context, options, choice, consequences and a review trigger in an architecture decision record.

Common misconceptions to test:

- A monolith can be well-modularized and horizontally replicated.
- HTTP and events both create contracts. Events can still tightly couple participants through schemas, timing or assumptions about ordering.
- Independent deployment requires backward compatibility and ownership. Separate containers alone do not provide it.
- A Kubernetes rollout manages workload state. It cannot verify that an order was correctly reserved or an ERP record reconciled.

## 7. Knowledge verification

{% include handbook/quiz.html id="architecture-styles" %}

{% include handbook/quiz.html id="architecture-communication" %}

{% include handbook/quiz.html id="architecture-migration" %}

### Reasoning exercises

1. **ERP unavailable for five minutes.** Draw the data owners and request path. Define what the customer sees, which effects must finish immediately, what survives the outage and how ERP Integration reconciles afterwards.
2. **Notifications lag during promotions.** Compare an isolated worker inside the existing application with a separately deployed service. Identify the side-effect and retry boundaries, data to collect, expected benefit and conditions that would stop the experiment.
3. **Inventory disagrees with Orders after a timeout.** Describe what is known, what remains uncertain, which team owns recovery and how a retry can avoid a second reservation.

### Interview questions

- **Junior** — What makes a monolith a monolith? Give one example of high cohesion at Atlas Commerce and explain why it helps.
- **Mid-level** — Why can synchronous reservation produce an unknown outcome? Compare retrying an HTTP call with replaying an order event.
- **Senior** — Which capability would you extract first, if any? Defend the decision using quality targets, data ownership, deployment independence, migration evidence and rollback conditions.

### Key takeaways

Organize around business invariants and explicit ownership. Choose deployment and communication boundaries by examining how changes and failures propagate. Measure the reason for an extraction, move one path at a time and preserve a credible recovery plan.

### Official references

- [JDK 25 documentation](https://docs.oracle.com/en/java/javase/25/) and [Java SE 25 JVM specification](https://docs.oracle.com/javase/specs/jvms/se25/html/index.html)
- [Spring Boot reference](https://docs.spring.io/spring-boot/) and [Spring Modulith fundamentals](https://docs.spring.io/spring-modulith/reference/fundamentals.html)
- [Apache Camel enterprise integration patterns](https://camel.apache.org/components/latest/eips/enterprise-integration-patterns.html) and [Apache Kafka documentation](https://kafka.apache.org/documentation/)
- [Docker Build](https://docs.docker.com/build/), [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/) and [Jenkins Pipeline](https://www.jenkins.io/doc/book/pipeline/)
- [Domain analysis](https://learn.microsoft.com/en-us/azure/architecture/microservices/model/domain-analysis), [Saga pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/saga) and [Strangler Fig pattern](https://learn.microsoft.com/en-us/azure/architecture/patterns/strangler-fig)

{% include handbook/lesson-end.html %}
