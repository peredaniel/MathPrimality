//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import Foundation
import MathPrimality

/// Prime computations for the example app. They are `nonisolated` and `async`, so they run off the main actor.
enum PrimeCalculator {
    /// The `n`-th prime, counting from 1 (the first prime is 2).
    ///
    /// Uses the bounded sieve up to Rosser's upper bound `n (ln n + ln ln n)`, valid for `n ≥ 6`.
    nonisolated static func nthPrime(_ n: Int) async -> Int {
        precondition(n >= 1, "n must be at least 1")
        let x = Double(max(n, 6))
        let bound = Int((x * (log(x) + log(log(x)))).rounded(.up))
        var primes = EratosthenesSieve(upTo: bound).dropFirst(n - 1).makeIterator()
        return primes.next()!
    }

    /// Every prime in `range`.
    nonisolated static func primes(in range: ClosedRange<Int>) async -> [Int] {
        EratosthenesSieve(upTo: range.upperBound).filter { $0 >= range.lowerBound }
    }
}
