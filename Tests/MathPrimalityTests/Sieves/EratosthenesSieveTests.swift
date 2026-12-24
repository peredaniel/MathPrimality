//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import MathPrimality
import MathPrimalityTestSupport
import Testing

@Suite("Eratosthenes sieve")
struct EratosthenesSieveTests {
    let primes = PrimeList(.upTo100000).primes

    @Test("Bounded sieve generates every prime up to 100 000")
    func boundedSieveGeneratesPrimes() {
        #expect(Array(EratosthenesSieve(upTo: 100_000)) == primes)
    }

    @Test("Unbounded sieve generates the first primes in order")
    func unboundedSieveGeneratesPrimes() {
        #expect(Array(EratosthenesSieve().prefix(primes.count)) == primes)
    }

    @Test("Bounded sieve includes the limit when it is prime")
    func boundedSieveIncludesLimit() {
        #expect(Array(EratosthenesSieve(upTo: 13)) == [2, 3, 5, 7, 11, 13])
    }

    @Test("Bounded sieve is empty below 2", arguments: [-10, -1, 0, 1])
    func boundedSieveIsEmptyBelowTwo(limit: Int) {
        #expect(Array(EratosthenesSieve(upTo: limit)).isEmpty)
    }

    @Test("A sieve can be iterated more than once")
    func sieveCanBeIteratedTwice() {
        let bounded = EratosthenesSieve(upTo: 50)
        #expect(Array(bounded) == Array(bounded))

        let unbounded = EratosthenesSieve()
        #expect(Array(unbounded.prefix(10)) == Array(unbounded.prefix(10)))
    }

    @Test("An iterator resumes where it stopped")
    func iteratorResumes() {
        var iterator = EratosthenesSieve().makeIterator()
        let firstTen = (0..<10).compactMap { _ in iterator.next() }
        let nextTen = (0..<10).compactMap { _ in iterator.next() }
        #expect(firstTen + nextTen == Array(primes.prefix(20)))
    }
}
