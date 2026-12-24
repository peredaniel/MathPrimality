//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import SwiftUI

/// Computes the n-th prime with the bounded sieve of Eratosthenes.
struct NthPrimeView: View {
    private static let validRange = 1...1_000_000

    @State private var input = ""
    @State private var result: (position: Int, prime: Int)?
    @State private var isComputing = false

    private var position: Int? {
        Int(input).flatMap { Self.validRange.contains($0) ? $0 : nil }
    }

    var body: some View {
        Form {
            Section {
                TextField("Position (1 – 1,000,000)", text: $input)
                    .keyboardType(.numberPad)
                    .font(.body.monospacedDigit())
                Button("Compute", action: compute)
                    .disabled(position == nil || isComputing)
            }

            Section("Result") {
                if isComputing {
                    ProgressView()
                } else if let result {
                    LabeledContent("Prime #\(result.position)", value: result.prime.formatted())
                        .font(.body.monospacedDigit())
                } else {
                    Text("Enter a position to find the prime there.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("n-th prime")
    }

    private func compute() {
        guard let position else { return }
        isComputing = true
        Task {
            let prime = await PrimeCalculator.nthPrime(position)
            result = (position, prime)
            isComputing = false
        }
    }
}

#Preview {
    NavigationStack { NthPrimeView() }
}
