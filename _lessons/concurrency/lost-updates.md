---
title: Why two increments can produce one
lesson_id: lost-updates
module: concurrency
order: 10
summary: Predict a lost update and see what changes when both threads acquire the same monitor.
concepts: [race condition, atomicity, monitor, synchronized, interleaving, shared state]
prerequisites: [java-25-baseline]
objectives:
  - Predict the final value of an overlapping read-modify-write schedule.
  - Explain how a shared monitor protects a compound update.
reviewed_on: 2026-12-09
versions: [Java 25]
mermaid: true
---

{% include handbook/lesson-start.html %}

## The invariant

A fulfillment counter begins at zero. Each completed increment should contribute one to the total. An expression such as `count++` has the semantics of reading the old value, computing a new one and storing it. Concurrent callers can both read the same old value and overwrite each other's contribution.

```mermaid
sequenceDiagram
    participant A as Thread A
    participant C as Counter
    participant B as Thread B
    A->>C: Read 0
    B->>C: Read 0
    A->>C: Write 1
    B->>C: Write 1
```

Both threads read zero before either writes. Each stores one, so two completed increments leave the counter at one.

## Protect the whole update

A `synchronized` block around the entire update gives mutual exclusion when both threads use the same monitor. Unlocking a monitor happens-before a later lock of that same monitor. Protect all access using the same synchronization policy. Marking the counter `volatile` alone addresses visibility but does not make the entire read-modify-write atomic.

{% include handbook/lost-updates.html %}

The simulation shows two chosen schedules. It leaves out compiler optimizations, hardware memory effects and real thread scheduling.

{% include handbook/quiz.html id="lost-updates" %}

## Practice

Save the following as `CounterLab.java` in a scratch directory. The barrier forces the two reads to happen before either write in the first case. Both tasks are joined before the main thread prints the result.

```java
import java.util.concurrent.BrokenBarrierException;
import java.util.concurrent.CyclicBarrier;

class CounterLab {
    private int count;
    private final CyclicBarrier bothRead = new CyclicBarrier(2);

    private void overlappingIncrement() {
        int snapshot = count;
        try {
            bothRead.await();
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException(interrupted);
        } catch (BrokenBarrierException broken) {
            throw new IllegalStateException(broken);
        }
        count = snapshot + 1;
    }

    private synchronized void protectedIncrement() {
        count++;
    }

    private static void runBoth(Runnable increment) throws InterruptedException {
        Thread first = Thread.ofPlatform().start(increment);
        Thread second = Thread.ofPlatform().start(increment);
        first.join();
        second.join();
    }

    public static void main(String[] args) throws InterruptedException {
        var overlapping = new CounterLab();
        runBoth(overlapping::overlappingIncrement);
        System.out.println("Overlapping: " + overlapping.count);

        var protectedCounter = new CounterLab();
        runBoth(protectedCounter::protectedIncrement);
        System.out.println("Protected: " + protectedCounter.count);
    }
}
```

Run `java CounterLab.java` with JDK 25. Expect `Overlapping: 1` and `Protected: 2`. Remove the scratch file after the exercise.

## References

- [Java SE 25 Language Specification, threads and locks](https://docs.oracle.com/javase/specs/jls/se25/html/jls-17.html)
- [Java SE 25 Language Specification, postfix increment](https://docs.oracle.com/javase/specs/jls/se25/html/jls-15.html#jls-15.14.2)
- [Java SE 25 CyclicBarrier](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/util/concurrent/CyclicBarrier.html)

{% include handbook/lesson-end.html %}
