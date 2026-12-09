---
title: Establish a Java 25 baseline
lesson_id: java-25-baseline
module: java
order: 10
summary: Separate language, library and runtime changes before making an upgrade decision.
concepts: [JDK, JVM, class files, release, preview, compatibility]
prerequisites: []
objectives:
  - Distinguish the language, standard library and runtime layers of a Java release.
  - Verify which JDK compiles and runs a small application.
reviewed_on: 2026-12-09
versions: [Java 25]
---

{% include handbook/lesson-start.html %}

## What a Java version describes

The Java language specification defines valid source programs and their semantics. The JVM specification describes class files and the abstract machine. The Java SE API specifies libraries a program can use. A JDK distribution supplies an implementation and tools such as `javac` and `java`.

When upgrading an order service, identify the layer affected by each change. A compiler can reject source syntax. A runtime can reject a class file targeting a newer release. A library may rely on behavior or APIs outside the source file you changed. Check the compiler, test JVM and deployment JVM separately.

## Choose a release target

`javac --release 25` selects the language rules, platform APIs and class-file target for Java 25 on a compiler that supports that target. A release target cannot verify the behavior of third-party libraries, instrumentation or production configuration. Preview features have separate opt-in flags and release-specific compatibility requirements. The pilot examples use final Java features.

## Practice

With a JDK 25 installation selected, save this program as `ReleaseCheck.java` in a scratch directory.

```java
class ReleaseCheck {
    public static void main(String[] args) {
        System.out.println(Runtime.version().feature());
    }
}
```

```console
javac -version
java -version
javac --release 25 ReleaseCheck.java
java ReleaseCheck
```

Expect both tools to report a 25-series version and the program to print `25`. If a tool reports a different release, inspect how your shell resolves that executable. Remove the scratch directory when finished.

## References

- [JDK 25 documentation](https://docs.oracle.com/en/java/javase/25/)
- [JDK 25 javac reference](https://docs.oracle.com/en/java/javase/25/docs/specs/man/javac.html)

{% include handbook/lesson-end.html %}
