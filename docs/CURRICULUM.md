# Curriculum

The learner should be able to explain Java backend behavior, diagnose production symptoms using evidence, and justify operational and architectural trade-offs. [The roadmap data](../_data/handbook.yml) owns the ordered catalog. Module and lesson front matter own their routes and lesson ordering.

## Learning sequence

Begin with Linux processes, networking, SQL and test isolation. Study Java 25 and the JVM, then concurrency and Spring Boot. Introduce the modular monolith before Kafka and the delivery track. Revisit migration after learning data ownership, event delivery and rollback.

## Outcomes by module

1. **Computer Science and Linux Fundamentals** — explain complexity, processes, files and resource pressure.
2. **Java Core, Java 25 and JVM Internals** — reason about collections, generics, class loading, memory and GC. Pilot lesson: `java-25-baseline`.
3. **Concurrency, Multithreading and Virtual Threads** — explain atomicity, visibility, deadlock and workload suitability. Pilot lesson: `lost-updates`.
4. **Software Engineering Principles and Design Patterns** — compare cohesion, coupling, composition and patterns in context.
5. **Networking and Web Fundamentals** — trace DNS, TCP, TLS and HTTP requests through a proxy.
6. **Databases, SQL and Persistence** — justify index, query, transaction and persistence choices.
7. **Spring and Spring Boot** — explain dependency injection, configuration, transactions and observability. Pilot lesson: `module-boundaries`.
8. **Testing and Debugging** — select unit, integration and contract tests and interpret diagnostic evidence.
9. **Software Architecture and Microservices** — evaluate boundaries, extraction decisions and rollback. See the [12-topic architecture track](ARCHITECTURE_TRACK.md).
10. **Apache Camel and Enterprise Integration** — design routes, transformations and failure policies.
11. **Apache Kafka and Event-Driven Architecture** — reason about partitions, groups, offsets, lag and replay.
12. **Docker and Containerization** — build reproducible images and explain runtime isolation.
13. **Kubernetes and Container Orchestration** — reason about workloads, probes, lifecycles and rollouts.
14. **Jenkins and CI/CD** — build a pipeline that gates and promotes the same artifact.
15. **Distributed Systems and System Design** — reason about consistency, replication, capacity and failure budgets.
16. **Backend Security** — threat-model authentication, authorization, credentials and data flows.
17. **Technical Interview Preparation** — explain Java behavior, debug a scenario and communicate design trade-offs.
18. **AI for Software Engineers** — evaluate generated code and measure outcomes with synthetic inputs.

## Capstone

A fictional order-fulfillment modular monolith evolves through one bounded extraction. Capture an operational baseline, document the extraction decision, assign data ownership, reconcile backfill, introduce an outbox and Kafka, and exercise compatibility, cutover and rollback. Package the workloads with Docker, deploy to local Kubernetes and teach promotion with Jenkins.
