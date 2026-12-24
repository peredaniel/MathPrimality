//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

public extension BinaryInteger {
    /// Whether the number is prime.
    ///
    /// Uses the deterministic Miller–Rabin test, so the answer is exact. Negative numbers, 0 and 1 are not prime.
    ///
    /// - Precondition: The value fits in a `UInt64`.
    var isPrime: Bool {
        guard self >= 2 else { return false }
        guard let n = UInt64(exactly: self) else {
            preconditionFailure("isPrime supports values up to UInt64.max")
        }
        return MillerRabinPrimalityTest.test(n)
    }
}
