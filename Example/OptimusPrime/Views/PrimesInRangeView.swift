//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import SwiftUI

/// Lists every prime between two numbers with the bounded sieve of Eratosthenes.
struct PrimesInRangeView: View {
    private static let maximum = 10_000_000

    @State private var lowerInput = ""
    @State private var upperInput = ""
    @State private var primes: [Int]?
    @State private var isComputing = false

    private var range: ClosedRange<Int>? {
        guard let lower = Int(lowerInput), let upper = Int(upperInput),
              lower >= 0, lower <= upper, upper <= Self.maximum else { return nil }
        return lower...upper
    }

    var body: some View {
        List {
            Section {
                TextField("From", text: $lowerInput)
                    .keyboardType(.numberPad)
                TextField("To (up to 10,000,000)", text: $upperInput)
                    .keyboardType(.numberPad)
                Button("Compute", action: compute)
                    .disabled(range == nil || isComputing)
            }
            .font(.body.monospacedDigit())

            if isComputing {
                Section { ProgressView() }
            } else if let primes {
                Section("\(primes.count.formatted()) primes") {
                    ForEach(primes, id: \.self) { prime in
                        Text(prime.formatted())
                            .font(.body.monospacedDigit())
                    }
                }
            }
        }
        .navigationTitle("Primes in a range")
    }

    private func compute() {
        guard let range else { return }
        isComputing = true
        Task {
            primes = await PrimeCalculator.primes(in: range)
            isComputing = false
        }
    }
}

#Preview {
    NavigationStack { PrimesInRangeView() }
}
