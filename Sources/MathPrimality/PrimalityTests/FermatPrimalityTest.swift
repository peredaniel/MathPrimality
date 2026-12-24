//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

/// The Fermat primality test.
///
/// An academic example of primality testing based on the converse of
/// [Fermat's little theorem](https://en.wikipedia.org/wiki/Fermat%27s_little_theorem): if `n` is prime, then
/// `a^(n-1) ≡ 1 (mod n)` for every base `a` coprime to `n`.
///
/// Only bases coprime to `n` are considered, so [Carmichael numbers](https://en.wikipedia.org/wiki/Carmichael_number)
/// always pass the test even though they are composite.
///
/// - With `iterations == 0` the test checks every base in `2...(n - 2)`. This is exhaustive but takes `O(n log n)`
///   time, so it is only practical for small numbers.
/// - With `iterations > 0` the test checks that many random bases coprime to `n`.
///
/// - Returns: `true` if `n` is probably prime (or a Carmichael number), `false` if it is composite.
public enum FermatPrimalityTest: PrimalityTest {
    public static func test(
        _ n: UInt64,
        iterations k: Int,
        using generator: inout some RandomNumberGenerator
    ) -> Bool {
        precondition(k >= 0, "The number of iterations must not be negative")
        if n == 2 || n == 3 { return true }
        guard n > 3, n & 1 == 1 else { return false }

        if k == 0 {
            return (2...(n - 2)).allSatisfy { isWitnessOfPrimality($0, for: n) }
        }

        for _ in 0..<k {
            guard isWitnessOfPrimality(randomCoprimeBase(for: n, using: &generator), for: n) else { return false }
        }
        return true
    }

    private static func isWitnessOfPrimality(_ a: UInt64, for n: UInt64) -> Bool {
        guard ModularArithmetic.gcd(a, n) == 1 else { return true }
        return ModularArithmetic.power(a, n - 1, modulus: n) == 1
    }

    /// A random base in `2...(n - 2)` coprime to `n`. Requires `n > 3`.
    private static func randomCoprimeBase(
        for n: UInt64,
        using generator: inout some RandomNumberGenerator
    ) -> UInt64 {
        var a: UInt64
        repeat {
            a = UInt64.random(in: 2...(n - 2), using: &generator)
        } while ModularArithmetic.gcd(a, n) != 1
        return a
    }
}
