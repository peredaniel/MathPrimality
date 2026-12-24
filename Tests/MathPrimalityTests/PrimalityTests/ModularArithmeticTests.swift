//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

@testable import MathPrimality
import Testing

@Suite("Modular arithmetic")
struct ModularArithmeticTests {
    @Test("Multiplies near UInt64.max without overflowing")
    func multipliesWithoutOverflow() {
        let m = UInt64.max
        // (m - 1)² = m² - 2m + 1 ≡ 1 (mod m)
        #expect(ModularArithmetic.multiply(m - 1, m - 1, modulus: m) == 1)
        // (2^63)² = 2^126 = 2^64 · 2^62 ≡ 2^62 (mod 2^64 - 1)
        #expect(ModularArithmetic.multiply(1 << 63, 1 << 63, modulus: m) == 1 << 62)
    }

    @Test("Computes modular powers", arguments: [
        (UInt64(2), UInt64(10), UInt64(1000), UInt64(24)),
        (3, 0, 7, 1),
        (5, 3, 1, 0),
        (UInt64.max - 1, 2, UInt64.max, 1),
    ])
    func computesPowers(base: UInt64, exponent: UInt64, modulus: UInt64, expected: UInt64) {
        #expect(ModularArithmetic.power(base, exponent, modulus: modulus) == expected)
    }

    @Test("Computes greatest common divisors", arguments: [
        (UInt64(12), UInt64(18), UInt64(6)), (17, 5, 1), (0, 9, 9), (9, 0, 9),
    ])
    func computesGCD(a: UInt64, b: UInt64, expected: UInt64) {
        #expect(ModularArithmetic.gcd(a, b) == expected)
    }
}
