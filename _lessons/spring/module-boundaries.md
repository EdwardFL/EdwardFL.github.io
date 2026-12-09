---
title: Draw a Spring Boot module boundary
lesson_id: module-boundaries
module: spring
order: 10
summary: Decide who owns an order transition and how another module can observe it.
concepts: [Spring Boot, Spring Modulith, modular monolith, ownership, integration]
prerequisites: [java-25-baseline, lost-updates]
objectives:
  - Identify which module owns an invariant and its persistence.
  - Define an explicit dependency that leaves room for later service extraction.
reviewed_on: 2026-12-09
versions: [Spring Modulith 2.2]
---

{% include handbook/lesson-start.html %}

## Start with one deployment

At Atlas Commerce, a fictional enterprise integration company, consider a Spring Boot application that accepts orders and schedules fulfillment. Orders decides when an order is accepted and owns writes to order records. Fulfillment owns its queue and decides how to schedule a shipment. Each module has a public contract and private implementation. Spring Modulith can derive a logical module model and verify structural dependencies.

The counter lesson showed what can go wrong when two threads update the same variable. Here the boundary answers a different question: which part of the application has authority to change order status? Within that owner, transactions and database constraints still matter for competing requests.

## Design the contract

Orders exposes an `OrderAccepted` event carrying an order ID and the information Fulfillment needs to schedule work. Fulfillment consumes the event and writes only its own records. Keep order repositories and schema changes within Orders. Record the dependency from Fulfillment to the public Orders event contract.

A local event can be a good starting point. Decide what should happen when Orders commits and Fulfillment fails. A future remote contract needs explicit delivery, retry and deduplication semantics. An in-process listener alone does not establish those guarantees.

## Practice

Sketch two packages, `orders` and `fulfillment`, and write a dependency rule for each. Draw one arrow for event consumption and place the order and shipping tables beside their owning modules. Then check these scenarios:

1. Fulfillment tries to write an order row after scheduling a shipment.
2. Orders changes its private repository implementation.
3. The same accepted-order event reaches Fulfillment twice.

Your design should route the first change through an Orders contract, keep the second change local, and give Fulfillment a way to reject or safely repeat duplicate work. Record which constraint has to survive if Fulfillment is extracted.

## References

- [Spring Modulith 2.2 fundamentals](https://docs.spring.io/spring-modulith/reference/2.2/fundamentals.html)
- [Spring Modulith working with application events](https://docs.spring.io/spring-modulith/reference/events.html)

{% include handbook/lesson-end.html %}
