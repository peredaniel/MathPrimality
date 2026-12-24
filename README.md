# MathPrimality

[![CI](https://github.com/peredaniel/MathPrimality/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/peredaniel/MathPrimality/actions/workflows/ci.yml)
[![Coverage Status](https://coveralls.io/repos/github/peredaniel/MathPrimality/badge.svg?branch=master)](https://coveralls.io/github/peredaniel/MathPrimality?branch=master)
[![Swift Package Manager](https://img.shields.io/badge/SPM-compatible-4BC51D.svg?style=flat)](https://swift.org/package-manager/)
[![Swift 6](https://img.shields.io/badge/Swift-6-orange.svg)](https://swift.org/)
[![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20tvOS%20%7C%20macOS%20%7C%20watchOS%20%7C%20visionOS%20%7C%20Linux-lightgrey.svg)](#requirements)
[![License](https://img.shields.io/github/license/peredaniel/MathPrimality)](https://github.com/peredaniel/MathPrimality/blob/master/LICENSE)

MathPrimality provides several algorithms to test the primality of a given number. It includes both Fermat and Miller-Rabin primality tests. Also, it includes an implementation of the Eratosthenes Sieve to compute sequences of prime numbers.

## Purpose and disclaimer

This package is not intended to be used in production code. This is a repository used as example in talks and tech meetings, to demonstrate usage of unit tests, performance tests, CI setup and coverage reports. Of course, the algorithms provided are accurate and you can use it in your app if needed. Also, I'll keep releases stable. Let me know if there's anything I missed by opening an issue!

## Requirements

| Version | Requirements                                                                              |
|:--------|:------------------------------------------------------------------------------------------|
| 2.0.0   | Swift 6.0+ (Xcode 16+)<br>iOS 15+, tvOS 15+, macOS 12+, watchOS 8+, visionOS 1+, or Linux |
| 1.0.0   | Xcode 10.0+<br>Swift 4.2+<br>iOS 10.0+, tvOS 10.0+                                        |

## Installation

MathPrimality is distributed with the [Swift Package Manager](https://swift.org/package-manager/). Carthage is no longer supported as of version 2.0.0.

### In a package

Add MathPrimality to the dependencies in your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/peredaniel/MathPrimality.git", from: "2.0.0"),
],
```

And then add it to the targets that use it:

```swift
.target(name: "YourTarget", dependencies: ["MathPrimality"]),
```

### In an Xcode project

Choose **File › Add Package Dependencies…**, enter `https://github.com/peredaniel/MathPrimality.git` and pick the version rule **Up to Next Major Version** from `2.0.0`.

## Getting started

After installing the package, you can import the module by adding the following line in the "header" of any of your Swift files:

```swift
import MathPrimality
```

### Is it prime?

The quickest way to test a number is the `isPrime` property, available on every integer type:

```swift
97.isPrime                         // true
UInt64(18_446_744_073_709_551_557).isPrime // true, the largest 64-bit prime
561.isPrime                        // false
```

It uses the deterministic Miller-Rabin test described below, so the answer is exact for every number up to `UInt64.max`.

### Primality tests

A "primality test" is any type conforming to the `PrimalityTest` protocol:

```swift
public protocol PrimalityTest {
    static func test(_ n: UInt64, iterations k: Int, using generator: inout some RandomNumberGenerator) -> Bool
}
```

The protocol extension adds overloads that take an `Int` (negative numbers are never prime) and that use the system random number generator, so most of the time you'll simply write `test(number)` or `test(number, iterations: k)`.

The parameters represent the following:
* `n` is the number that we are testing for primality. Both `Int` and `UInt64` are accepted, and all internal computations are done with full-width 64-bit arithmetic, so they don't overflow.
* `k` is the number of iterations that the primality test must run. Most primality tests, including the two implementations provided, are probabilistic algorithms. That is, algorithms that are run a certain number of times, each time with a random base. You may run the deterministic version of the algorithm by passing 0, which is the default. In most cases, 10 iterations are fast enough and have a sufficiently high rate of success.
* `generator` is the random number generator used to pick the bases. Pass a seeded generator if you need reproducible results, for instance in tests.

#### Fermat primality test

Fermat primality test is based on the "reverse" of [Fermat's Little Theorem](https://en.wikipedia.org/wiki/Fermat%27s_little_theorem) to test primality. Note that we quote "reverse" in purpose, since Fermat's Little Theorem does have an implication only in one direction (*if a is prime, then ...*). As a consequence, there are composite numbers which give false positives using Fermat's primality test. For instance, all of the [Carmichael Numbers](https://en.wikipedia.org/wiki/Carmichael_number) are composite numbers satisfying the thesis of Fermat's Theorem.

We can use the deterministic version of the test wherever we want by using the following code:
```swift
FermatPrimalityTest.test(number)
```
The deterministic version checks every base between 2 and `number - 2`, so it is only practical for small numbers.

In case we want to use the probabilistic version, we must use the following code:
```swift
FermatPrimalityTest.test(number, iterations: iterations)
```
where `iterations` is the number of random bases we want to try.

#### Miller-Rabin primality test

Miller-Rabin primality uses a different property natural to prime numbers to test for primality, and overcomes the drawback posed by Carmichael Numbers in Fermat's primality test.

We can use the deterministic version of the test wherever we want by using the following code:
```swift
MillerRabinPrimalityTest.test(number)
```
The deterministic version uses the first twelve primes (2 to 37) as bases. That set is known to give the right answer for every number below 3.3 · 10²⁴, which covers every 64-bit integer, and it takes just twelve rounds.

In case we want to use the probabilistic version, we must use the following code:
```swift
MillerRabinPrimalityTest.test(number, iterations: iterations)
```
where `iterations` is the number of random bases we want to try. A composite number passes each round with probability at most 1/4.

### Sieves

Sieves are algorithms that, given an upper bound, they produce a sequence of prime numbers up to that limit. There are several different implementations of sieves. The most usual (which is the one that we include in the package) is the [Eratosthenes' Sieve](https://en.wikipedia.org/wiki/Sieve_of_Eratosthenes), but there also exist the [Sundaram's Sieve](https://en.wikipedia.org/wiki/Sieve_of_Sundaram) or the [Atkin's Sieve](https://en.wikipedia.org/wiki/Sieve_of_Atkin).

#### Eratosthenes' sieve

Eratosthenes' sieve is, in my opinion, the simplest and easiest sieve to understand and implement to generate prime numbers. The idea behind this sieve is the following:
1. Create a list of consecutive integers from 2 through n: (2, 3, 4, ..., n).
2. Initially, let `p = 2`, the smallest prime number.
3. Enumerate the multiples of `p` by counting in increments of `p` from `2 * p` to `n`, and mark them in the list (these will be `2 * p`, `3 * p`, `4 * p`, ...; the `p` itself should not be marked).
4. Find the first number greater than `p` in the list that is not marked. If there was no such number, stop. Otherwise, let `p` now equal this new number (which is the next prime), and repeat from step 3.
5. When the algorithm terminates, the numbers remaining not marked in the list are all the primes below `n`.

In fact, the algorithm can be easily speeded up (quite a lot) just by taking increments of `p` from `p * p` (instead of `2 * p`) to `n` in step 3.

In the implementation provided, `EratosthenesSieve` is a `Sequence` of `Int`. We can use it to compute the prime numbers up to a certain limit using the following code:
```swift
EratosthenesSieve(upTo: limit)
```
This creates a sequence of all the prime numbers between 2 and `limit` (including `limit` if it's prime).

We also include an unbounded version of Eratosthenes' sieve that enables us to compute primes up to any number we want. To do so, we can use the following code:
```swift
EratosthenesSieve().prefix(n)
```
This creates a sequence of the first `n` primes.

The main differences between the two implementations are the following:
* The bounded version of Eratosthenes' sieve computes the sequence up to a certain **upper bound**, whereas the unbounded version computes the sequence up to a certain **index**. For instance, if we want to compute the list of prime numbers between 1 and 1,000,000, the bounded version's code would read:
```swift
EratosthenesSieve(upTo: 1_000_000)
```
On the other hand, the unbounded version would read:
```swift
EratosthenesSieve().prefix(78_498)
```
since 78,498 is the index of the highest prime below 1,000,000.
* The bounded version of Eratosthenes' sieve is, by far, faster than the unbounded version. So, in case of knowing the upper limit of our sequence, it's better to use this version.
* A sieve is a value: every time we iterate it, it starts again from 2. To keep computing primes where a previous computation stopped, keep its iterator instead. With the unbounded version this means previous calculations are never lost:
```swift
var primes = EratosthenesSieve().makeIterator()
let first = primes.next()  // 2
let second = primes.next() // 3, without recomputing 2
```

### Example app: Optimus Prime

The `Example` folder contains a SwiftUI app (iOS 17+) that uses the package to check whether any 64-bit number is prime, find the n-th prime up to the millionth, and list the primes in a range up to 10,000,000. Open `Example/OptimusPrime.xcodeproj` and run the `OptimusPrime` scheme.

## Migrating from 1.x

Version 2.0.0 contains breaking changes:
* **Swift Package Manager only.** Carthage support and the Xcode framework project are gone.
* **Sieves are values.** In 1.x, a single `EratosthenesSieve` instance shared one iterator, so iterating it twice continued where the first iteration stopped. In 2.0, each iteration starts from 2. Keep an iterator from `makeIterator()` if you relied on the old behaviour.
* **`PriorityQueue` is internal.** It was public by accident.
* **The protocol requirement changed.** Types conforming to `PrimalityTest` now implement `test(_:iterations:using:)` for `UInt64`; the `Int` overload is provided by the protocol extension.
* **Probabilistic tests use random bases.** In 1.x, Fermat's probabilistic test used the bases 2 to `iterations`; it now picks random bases, like Miller-Rabin.
* **Deterministic Miller-Rabin is fast.** It now uses twelve fixed bases instead of `n - 1` of them, and the results are exact for all 64-bit numbers.

See [CHANGELOG.md](CHANGELOG.md) for the full list of changes.

## Contributing

This package has been developed to be used as test and demonstration code. Therefore, it's really far from being complete in any sense. Please don't hesitate to ask for additional demonstration code, or forking this repository if you want to use it for your own tests. In any case, if you feel that you can contribute to it in any way, don't hesitate to open an issue or a pull request with your idea, and we'll be happy to read and discuss it!

### Running the tests

```
swift test --skip MathPrimalityPerformanceTests     # unit tests (Swift Testing)
swift test -c release --filter MathPrimalityPerformanceTests # performance tests (XCTest)
```

To generate an LCOV coverage report like the one CI uploads to Coveralls:

```
swift test --no-parallel --enable-code-coverage --skip MathPrimalityPerformanceTests
scripts/coverage-lcov.sh
```

Run the tests serially when measuring coverage: the coverage counters are not atomic, so parallel tests can corrupt them.

### Code styling guide and formatter

We follow the [Kodeco (formerly Ray Wenderlich) Swift Style Guide](https://github.com/kodecocodes/swift-style-guide), except for the [Spacing](https://github.com/kodecocodes/swift-style-guide#spacing) section: we use **4 spaces** instead of 2 to indent.

To enforce the guidelines in the aforementioned code style guide, we use [SwiftFormat](https://github.com/nicklockwood/SwiftFormat). The set of rules is checked into this repository in the file `.swiftformat`, and CI checks it on every pull request. Before pushing any code, please [install SwiftFormat](https://github.com/nicklockwood/SwiftFormat#how-do-i-install-it) and execute the following command in the root directory of the project:
```
swiftformat .
```

This will re-format every `*.swift` file inside the project folder to follow the guidelines.

## Acknowledgments

Part of the code in this package comes from other projects in GitHub, some of those not maintained anymore.
* [Project Euler Swift](https://github.com/CAD97/ProjectEulerSwift) contains the original implementations of `Heap`, `PriorityQueue` and `Eratosthenes Sieve`.
