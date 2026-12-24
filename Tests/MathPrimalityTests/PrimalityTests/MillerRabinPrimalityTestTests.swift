//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

@testable import MathPrimality
import MathPrimalityTestSupport
import Testing

@Suite("Miller–Rabin primality test")
struct MillerRabinPrimalityTestTests {
    let primes = PrimeList(.upTo100000).primes

    @Test("Classifies every number up to 100 000 exactly")
    func classifiesNumbersUpTo100000() {
        let primeSet = Set(primes)
        for number in 1...100_000 {
            #expect(MillerRabinPrimalityTest.test(number) == primeSet.contains(number), "\(number)")
        }
    }

    @Test("Accepts every prime up to 100 000 with 10 random bases")
    func acceptsPrimesWith10Iterations() {
        for prime in primes {
            #expect(MillerRabinPrimalityTest.test(prime, iterations: 10), "\(prime)")
        }
    }

    @Test("Rejects Carmichael numbers", arguments: CarmichaelNumbersList.numbers)
    func rejectsCarmichaelNumbers(number: Int) {
        #expect(!MillerRabinPrimalityTest.test(number))
        #expect(!MillerRabinPrimalityTest.test(number, iterations: 10))
    }

    @Test("Handles the smallest inputs", arguments: [
        (-7, false), (-1, false), (0, false), (1, false), (2, true), (3, true), (4, false), (5, true),
    ])
    func handlesSmallInputs(number: Int, isPrime: Bool) {
        #expect(MillerRabinPrimalityTest.test(number) == isPrime)
        #expect(MillerRabinPrimalityTest.test(number, iterations: 10) == isPrime)
    }

    @Test("Accepts large 64-bit primes", arguments: LargePrimes.values)
    func acceptsLargePrimes(prime: UInt64) {
        #expect(MillerRabinPrimalityTest.test(prime))
        #expect(MillerRabinPrimalityTest.test(prime, iterations: 20))
    }

    @Test("Rejects large composites and strong pseudoprimes", arguments: LargeComposites.values)
    func rejectsLargeComposites(composite: UInt64) {
        #expect(!MillerRabinPrimalityTest.test(composite))
    }

    @Test("Is reproducible with a seeded generator")
    func isReproducibleWithSeededGenerator() {
        var generator = SeededGenerator(seed: 42)
        #expect(MillerRabinPrimalityTest.test(UInt64(1_000_000_007), iterations: 5, using: &generator))
        #expect(!MillerRabinPrimalityTest.test(UInt64(3_215_031_751), iterations: 5, using: &generator))
    }
}
