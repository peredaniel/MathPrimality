//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import MathPrimality
import MathPrimalityTestSupport
import XCTest

final class MillerRabinPrimalityTestPerformanceTests: XCTestCase {
    lazy var compositeNumbers = Array(Set(1...100_000).subtracting(Set(primes)))
    lazy var primes = PrimeList(.upTo100000).primes

    func testPerformanceOnDeterministicWithPrimeEntry() throws {
        let prime = try XCTUnwrap(primes.randomElement())
        measure {
            _ = MillerRabinPrimalityTest.test(prime)
        }
    }

    func testPerformanceOn10IterationsWithPrimeEntry() throws {
        let prime = try XCTUnwrap(primes.randomElement())
        measure {
            _ = MillerRabinPrimalityTest.test(prime, iterations: 10)
        }
    }

    func testPerformanceOnDeterministicWithCompositeEntry() throws {
        let composite = try XCTUnwrap(compositeNumbers.randomElement())
        measure {
            _ = MillerRabinPrimalityTest.test(composite)
        }
    }
}
