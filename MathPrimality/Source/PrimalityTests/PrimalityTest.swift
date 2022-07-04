//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

public protocol PrimalityTest {
    static func test(_ n: Int, iterations k: Int) -> Bool
}

extension PrimalityTest {
    /// Computes the greatest common divider (GCD) between two integers a and b
    /// - parameter a: `UInt64` value representing the first value of the pair for which we compute the GCD.
    /// - parameter b: `UInt64` value representing the second value of the pair for which we compute the GCD.
    /// - returns: `UInt64` value being the greatest common divider between `a` and `b`. Returns 1 if `a` and `b` are coprime.
    static func gcd(_ a: UInt64, _ b: UInt64) -> UInt64 {
        let r = a % b
        return r != 0 ? gcd(b, r) : b
    }

    /// Computes a random number between `1` and `n - 1`
    /// - parameter n: `UInt64` value representing the upper bound for the random number.
    /// - returns: `UInt64` random value between `1` and `n - 1`
    static func randomBase(_ n: UInt64) -> UInt64 {
        let range = UInt64.max - UInt64.max % (n - 2)
        var r: UInt64 = 0
        repeat {
            arc4random_buf(&r, MemoryLayout.size(ofValue: r))
        } while r >= range
        let a = r % (n - 2) + 2
        return gcd(a, n) == 1 ? a : randomBase(n)
    }

    /// Computes the result of an exponential with modulo.
    /// - parameter base: `UInt64` value representing the base for the exponential.
    /// - parameter exp: `UInt64` value representing the power for the exponential.
    /// - parameter m: `UInt64` representing the modulo to which the result of `base^exp` is computed.
    /// - returns: The result of the computation in a `UInt64` value.
    static func powmod64(_ base: UInt64, _ exp: UInt64, _ m: UInt64) -> UInt64 {
        if m == 1 { return 0 }

        var result: UInt64 = 1
        var b = base % m
        var e = exp

        while e > 0 {
            if e % 2 == 1 { result = multiply(result, b, module: m) }
            b = multiply(b, b, module: m)
            e >>= 1
        }

        return result
    }

    /// Computes the result of a multiplication with modulo (hopefully without overflow :] ).
    /// - parameter first: `UInt64` value representing the first number of the product.
    /// - parameter second: `UInt64` value representing the second number of the product.
    /// - parameter m: `UInt64` representing the modulo to which the result of `first * second` is computed.
    /// - returns: The result of the computation in a `UInt64` value.
    static func multiply(_ first: UInt64, _ second: UInt64, module m: UInt64) -> UInt64 {
        var result: UInt64 = 0
        var a = first
        var b = second

        while a != 0 {
            if a % 2 == 1 {
                // This may overflow if 'm' is a 64bit number && both 'result' and 'b' are very close to but smaller than 'm'.
                result = ((result % m) + (b % m)) % m
            }
            a >>= 1
            b = (b << 1) % m
        }

        return result
    }
}
