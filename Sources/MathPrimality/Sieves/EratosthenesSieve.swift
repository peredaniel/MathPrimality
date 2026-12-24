//
//  Original implementation: https://github.com/CAD97/ProjectEulerSwift/blob/master/ProjectEuler/PrimeSequence.swift
//  Added comments from: https://codereview.stackexchange.com/questions/136019/unbounded-sieve-of-eratosthenes-in-swift
//

/// The sequence of prime numbers, generated with the sieve of Eratosthenes.
///
/// `EratosthenesSieve` is a value type: every call to `makeIterator()` starts again from 2, so the same sieve can be
/// iterated as many times as needed. To keep computing primes where a previous computation stopped, hold on to an
/// iterator instead:
///
/// ```swift
/// var primes = EratosthenesSieve().makeIterator()
/// let first = primes.next()  // 2
/// let second = primes.next() // 3
/// ```
public struct EratosthenesSieve: Sequence, Sendable {
    private let limit: Int?

    /// The sequence of primes up to and including `limit`.
    ///
    /// The bounded sieve allocates `limit + 1` flags up front and is much faster than the unbounded one.
    public init(upTo limit: Int) {
        self.limit = limit
    }

    /// The unbounded sequence of prime numbers.
    ///
    /// Use `prefix(_:)` or `prefix(while:)` to take a finite number of primes.
    public init() {
        limit = nil
    }

    public func makeIterator() -> Iterator {
        Iterator(limit: limit)
    }

    /// An iterator over the primes of an ``EratosthenesSieve``.
    public struct Iterator: IteratorProtocol {
        // Exactly one of these is non-nil. Optional chaining mutates them in place, which avoids copying the
        // bounded sieve's flags on every call to `next()`.
        private var bounded: BoundedSieve?
        private var unbounded: UnboundedSieve?

        fileprivate init(limit: Int?) {
            if let limit {
                bounded = BoundedSieve(upTo: limit)
            } else {
                unbounded = UnboundedSieve()
            }
        }

        public mutating func next() -> Int? {
            if bounded != nil {
                return bounded?.next()
            }
            return unbounded?.next()
        }
    }
}

/// The classic sieve of Eratosthenes over `2...limit`.
private struct BoundedSieve: IteratorProtocol {
    private let limit: Int
    private var isComposite: [Bool]
    private var current = 2

    init(upTo limit: Int) {
        self.limit = limit
        isComposite = [Bool](repeating: false, count: max(limit + 1, 0))
    }

    mutating func next() -> Int? {
        while current <= limit {
            defer { current += 1 }
            guard !isComposite[current] else { continue }

            // Every composite below current² has a smaller prime factor, so it is already marked.
            if current <= limit / current {
                for multiple in stride(from: current * current, through: limit, by: current) {
                    isComposite[multiple] = true
                }
            }
            return current
        }
        return nil
    }
}

/// Lazy, unbounded sieve of Eratosthenes.
///
/// See https://www.cs.hmc.edu/~oneill/papers/Sieve-JFP.pdf
private struct UnboundedSieve: IteratorProtocol {
    /// The next odd multiple of a prime that the sieve will cross out.
    private struct PrimeCounter {
        let prime: Int
        let composite: Int

        /// The following odd multiple of `prime`, or `nil` if it does not fit in an `Int`.
        func next() -> PrimeCounter? {
            let (composite, overflow) = composite.addingReportingOverflow(2 * prime)
            return overflow ? nil : PrimeCounter(prime: prime, composite: composite)
        }
    }

    private var sieve = PriorityQueue<PrimeCounter> { $0.composite < $1.composite }
    private var candidate = 2

    mutating func next() -> Int? {
        if candidate == 2 {
            candidate = 3
            return 2
        }

        while let counter = sieve.peek(), counter.composite == candidate {
            while let counter = sieve.peek(), counter.composite == candidate {
                if let next = counter.next() {
                    sieve.replaceTop(with: next)
                } else {
                    _ = sieve.dequeue()
                }
            }
            candidate += 2
        }

        let prime = candidate
        let (square, overflow) = prime.multipliedReportingOverflow(by: prime)
        if !overflow {
            sieve.enqueue(PrimeCounter(prime: prime, composite: square))
        }
        candidate += 2
        return prime
    }
}
