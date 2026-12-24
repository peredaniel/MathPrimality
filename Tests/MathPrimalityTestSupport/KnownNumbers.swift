//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

/// Large primes that exercise 64-bit modular arithmetic.
public enum LargePrimes {
    public static let values: [UInt64] = [
        1_000_000_007,
        999_999_999_989,
        4_294_967_291, // 2^32 - 5, the largest 32-bit prime
        2_305_843_009_213_693_951, // 2^61 - 1, a Mersenne prime
        9_223_372_036_854_775_783, // 2^63 - 25, the largest prime below Int.max
        18_446_744_073_709_551_557, // 2^64 - 59, the largest 64-bit prime
    ]
}

/// Large composites, including strong pseudoprimes that fool Miller–Rabin for some bases.
public enum LargeComposites {
    public static let values: [UInt64] = [
        3_215_031_751, // strong pseudoprime to bases 2, 3, 5 and 7
        3_825_123_056_546_413_051, // strong pseudoprime to every prime base up to 23
        4_611_686_018_427_387_905, // 2^62 + 1
        9_223_372_036_854_775_807, // 2^63 - 1 (Int.max)
        18_446_743_979_220_271_189, // 4294967291 × 4294967279
        18_446_744_073_709_551_615, // 2^64 - 1 (UInt64.max)
    ]
}

/// A small, seedable random number generator (SplitMix64) for reproducible tests.
public struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
