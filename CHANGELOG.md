# Changelog

All notable changes to this project are documented in this file. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0]

### Added
- Swift Package Manager support, with Swift 6 language mode and strict concurrency checking.
- Support for macOS, watchOS, visionOS and Linux, in addition to iOS and tvOS.
- `BinaryInteger.isPrime`, an exact primality check for any value up to `UInt64.max`.
- `UInt64` overloads for the primality tests, plus `test(_:iterations:using:)`, which takes any
  `RandomNumberGenerator`.
- `EratosthenesSieve` is `Sendable`, and its iterator is public as `EratosthenesSieve.Iterator`.
- A rewritten SwiftUI example app (iOS 17+) in `Example/`.
- GitHub Actions CI with SwiftFormat lint, macOS and Linux tests, Apple platform builds and
  Coveralls coverage.

### Changed
- **Breaking:** `EratosthenesSieve` is a value type: each iteration starts again from 2. Keep an
  iterator to resume a computation.
- **Breaking:** `PrimalityTest` now requires `test(_:iterations:using:)` for `UInt64`. The `Int`
  overloads are provided by a protocol extension.
- **Breaking:** the probabilistic Fermat test picks random bases instead of the bases `2...k`.
- The deterministic Miller-Rabin test uses the fixed bases 2 to 37, so it is exact for all 64-bit
  numbers and runs in constant time, instead of trying `n - 1` bases. Its witness loop no longer
  needs the `s == 1` special case.
- Random bases come from `UInt64.random(in:using:)` instead of the Darwin-only `arc4random_buf`.
- Unit tests use Swift Testing. Performance tests stay on XCTest.

### Removed
- **Breaking:** Carthage support and the Xcode framework project.
- **Breaking:** `PriorityQueue` is no longer public.
- Travis CI, fastlane and slather.

### Fixed
- `FermatPrimalityTest.test(3)` crashed with 0 iterations.
- `EratosthenesSieve(upTo:)` crashed with a limit below -1.
- `p * p` in both sieves, and the composites in the unbounded sieve, could overflow `Int` for very
  large values.
- Modular multiplication now uses full-width arithmetic. The old helper overflowed for moduli of
  2^63 and above, which the `Int`-only 1.x API never reached but the new `UInt64` inputs would.

## [1.0.0]

Initial release: Fermat and Miller-Rabin primality tests, and bounded and unbounded sieves of
Eratosthenes, distributed with Carthage.

[2.0.0]: https://github.com/peredaniel/MathPrimality/compare/1.0.0...2.0.0
[1.0.0]: https://github.com/peredaniel/MathPrimality/releases/tag/1.0.0
