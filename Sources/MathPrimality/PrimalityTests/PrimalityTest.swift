//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

/// An algorithm that decides whether an integer is (probably) prime.
///
/// Conforming types implement `test(_:iterations:using:)` for `UInt64` inputs; the protocol
/// extension provides convenience overloads for `Int` and for the system random number generator.
///
/// The `iterations` parameter selects the flavour of the algorithm:
/// - `0` runs the deterministic version of the algorithm.
/// - Any positive value runs the probabilistic version, testing that many random bases.
public protocol PrimalityTest {
    /// Tests `n` for primality.
    ///
    /// - Parameters:
    ///   - n: The number to test.
    ///   - k: The number of random bases to try, or `0` to run the deterministic version.
    ///   - generator: The random number generator used to pick bases when `k > 0`.
    /// - Returns: `true` if `n` is (probably) prime, `false` if it is certainly composite.
    static func test<R: RandomNumberGenerator>(_ n: UInt64, iterations k: Int, using generator: inout R) -> Bool
}

public extension PrimalityTest {
    /// Tests `n` for primality, picking random bases with the system random number generator.
    static func test(_ n: UInt64, iterations k: Int = 0) -> Bool {
        var generator = SystemRandomNumberGenerator()
        return test(n, iterations: k, using: &generator)
    }

    /// Tests `n` for primality. Negative numbers are never prime.
    static func test<R: RandomNumberGenerator>(_ n: Int, iterations k: Int, using generator: inout R) -> Bool {
        guard let n = UInt64(exactly: n) else { return false }
        return test(n, iterations: k, using: &generator)
    }

    /// Tests `n` for primality, picking random bases with the system random number generator.
    /// Negative numbers are never prime.
    static func test(_ n: Int, iterations k: Int = 0) -> Bool {
        var generator = SystemRandomNumberGenerator()
        return test(n, iterations: k, using: &generator)
    }
}

// MARK: - Modular arithmetic helpers

enum ModularArithmetic {
    /// The greatest common divisor of `a` and `b`.
    static func gcd(_ a: UInt64, _ b: UInt64) -> UInt64 {
        var (a, b) = (a, b)
        while b != 0 {
            (a, b) = (b, a % b)
        }
        return a
    }

    /// `(a * b) mod m`, computed without overflow for any 64-bit operands.
    static func multiply(_ a: UInt64, _ b: UInt64, modulus m: UInt64) -> UInt64 {
        precondition(m > 0, "Modulus must be positive")
        let (high, low) = a.multipliedFullWidth(by: b)
        return m.dividingFullWidth((high % m, low)).remainder
    }

    /// `(base ^ exponent) mod m`, by binary exponentiation.
    static func power(_ base: UInt64, _ exponent: UInt64, modulus m: UInt64) -> UInt64 {
        precondition(m > 0, "Modulus must be positive")
        if m == 1 { return 0 }

        var result: UInt64 = 1
        var base = base % m
        var exponent = exponent

        while exponent > 0 {
            if exponent & 1 == 1 { result = multiply(result, base, modulus: m) }
            base = multiply(base, base, modulus: m)
            exponent >>= 1
        }

        return result
    }
}
