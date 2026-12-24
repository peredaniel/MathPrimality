//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

/// The Miller–Rabin primality test.
///
/// One of the most widely used primality tests. Unlike the Fermat test, it is not fooled by Carmichael numbers.
///
/// - With `iterations == 0` the test uses the first twelve primes (2 to 37) as bases. This set is known to give the
///   correct answer for every `n < 3.3 · 10^24`, so the result is exact for every 64-bit input.
/// - With `iterations > 0` the test checks that many random bases. A composite number passes a single round with
///   probability at most 1/4.
///
/// - Returns: `true` if `n` is (probably) prime, `false` if it is certainly composite.
public enum MillerRabinPrimalityTest: PrimalityTest {
    /// Bases that make the test deterministic for every 64-bit integer.
    static let deterministicBases: [UInt64] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]

    public static func test<R: RandomNumberGenerator>(
        _ n: UInt64,
        iterations k: Int,
        using generator: inout R
    ) -> Bool {
        precondition(k >= 0, "The number of iterations must not be negative")
        if n < 2 { return false }
        for p in deterministicBases where n % p == 0 {
            return n == p
        }

        // Write n - 1 as d · 2^s with d odd.
        let s = (n - 1).trailingZeroBitCount
        let d = (n - 1) >> s

        if k == 0 {
            return deterministicBases.allSatisfy { !isWitnessOfCompositeness($0, n: n, d: d, s: s) }
        }

        for _ in 0..<k {
            let a = UInt64.random(in: 2...(n - 2), using: &generator)
            if isWitnessOfCompositeness(a, n: n, d: d, s: s) { return false }
        }
        return true
    }

    /// Whether `a` proves that `n` is composite, where `n - 1 = d · 2^s` with `d` odd.
    private static func isWitnessOfCompositeness(_ a: UInt64, n: UInt64, d: UInt64, s: Int) -> Bool {
        var x = ModularArithmetic.power(a, d, modulus: n)
        if x == 1 || x == n - 1 { return false }

        for _ in 1..<s {
            x = ModularArithmetic.multiply(x, x, modulus: n)
            if x == n - 1 { return false }
            if x == 1 { return true }
        }
        return true
    }
}
