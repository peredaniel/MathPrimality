//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

@testable import MathPrimality
import MathPrimalityTestSupport
import Testing

@Suite("Fermat primality test")
struct FermatPrimalityTestTests {
    let primes = PrimeList(.upTo100000).primes

    @Test("Accepts every prime up to 100 000 with 10 random bases")
    func acceptsPrimesWith10Iterations() {
        for prime in primes {
            #expect(FermatPrimalityTest.test(prime, iterations: 10), "\(prime)")
        }
    }

    @Test("Is fooled by Carmichael numbers", arguments: CarmichaelNumbersList.numbers)
    func isFooledByCarmichaelNumbers(number: Int) {
        #expect(FermatPrimalityTest.test(number))
        #expect(FermatPrimalityTest.test(number, iterations: 10))
    }

    @Test("Rejects every non-Carmichael composite up to 100 000")
    func rejectsNonCarmichaelComposites() {
        let excluded = Set(primes).union(CarmichaelNumbersList.numbers)
        for number in 1...100_000 where !excluded.contains(number) {
            #expect(!FermatPrimalityTest.test(number), "\(number)")
        }
    }

    @Test("Handles the smallest inputs", arguments: [
        (-7, false), (-1, false), (0, false), (1, false), (2, true), (3, true), (4, false), (5, true),
    ])
    func handlesSmallInputs(number: Int, isPrime: Bool) {
        #expect(FermatPrimalityTest.test(number) == isPrime)
        #expect(FermatPrimalityTest.test(number, iterations: 10) == isPrime)
    }

    @Test("Accepts large 64-bit primes", arguments: LargePrimes.values)
    func acceptsLargePrimes(prime: UInt64) {
        #expect(FermatPrimalityTest.test(prime, iterations: 20))
    }

    @Test("Is reproducible with a seeded generator")
    func isReproducibleWithSeededGenerator() {
        var generator = SeededGenerator(seed: 42)
        #expect(FermatPrimalityTest.test(1_000_000_007, iterations: 5, using: &generator))
        #expect(!FermatPrimalityTest.test(1_000_000_009 * 3, iterations: 5, using: &generator))
    }

    /// About 43% of the bases in 2...559 share a factor with 561 = 3 · 11 · 17, and as a Carmichael number 561
    /// passes every coprime base, so all 100 rounds run and some random draws are retried.
    @Test("Retries random bases that are not coprime to n")
    func retriesNonCoprimeBases() {
        var generator = SeededGenerator(seed: 561)
        #expect(FermatPrimalityTest.test(UInt64(561), iterations: 100, using: &generator))
    }
}
