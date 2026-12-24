//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import MathPrimality
import MathPrimalityTestSupport
import Testing

@Suite("BinaryInteger.isPrime")
struct IsPrimeTests {
    @Test("Matches the list of primes up to 100 000")
    func matchesPrimeList() {
        let primes = Set(PrimeList(.upTo100000).primes)
        for number in -10...100_000 {
            #expect(number.isPrime == primes.contains(number), "\(number)")
        }
    }

    @Test("Works with other integer types")
    func worksWithOtherIntegerTypes() {
        #expect(UInt8(251).isPrime)
        #expect(!Int16(-7).isPrime)
        #expect(UInt64(18_446_744_073_709_551_557).isPrime)
        #expect(!UInt64.max.isPrime)
    }
}
