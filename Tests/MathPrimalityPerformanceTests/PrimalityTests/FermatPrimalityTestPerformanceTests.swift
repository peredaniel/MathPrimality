//  Copyright © 2019 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import MathPrimality
import MathPrimalityTestSupport
import XCTest

final class FermatPrimalityTestPerformanceTests: XCTestCase {
    lazy var carmichaelNumbers = CarmichaelNumbersList.numbers
    lazy var compositeNonCarmichaelNumbers = Array(
        Set(1...100_000).subtracting(Set(primes))
            .subtracting(Set(carmichaelNumbers))
    )
    lazy var primes = PrimeList(.upTo100000).primes

    func testPerformanceOnDeterministicWithPrimeEntry() throws {
        let prime = try XCTUnwrap(primes.randomElement())
        measure {
            _ = FermatPrimalityTest.test(prime)
        }
    }

    func testPerformanceOn10IterationsWithPrimeEntry() throws {
        let prime = try XCTUnwrap(primes.randomElement())
        measure {
            _ = FermatPrimalityTest.test(prime, iterations: 10)
        }
    }

    func testPerformanceOnDeterministicWithCarmichaelNumberEntry() throws {
        let carmichaelNumber = try XCTUnwrap(carmichaelNumbers.randomElement())
        measure {
            _ = FermatPrimalityTest.test(carmichaelNumber)
        }
    }

    func testPerformanceOnDeterministicWithCompositeEntry() throws {
        let composite = try XCTUnwrap(compositeNonCarmichaelNumbers.randomElement())
        measure {
            _ = FermatPrimalityTest.test(composite)
        }
    }
}
