//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import MathPrimality
import SwiftUI

/// Tests any 64-bit number for primality with the deterministic Miller–Rabin test.
struct PrimeCheckView: View {
    @State private var input = ""

    private var number: UInt64? { UInt64(input) }

    var body: some View {
        Form {
            Section {
                TextField("A number up to \(UInt64.max)", text: $input)
                    .keyboardType(.numberPad)
                    .font(.body.monospacedDigit())
            } footer: {
                Text("Exact for every number up to 2⁶⁴ − 1.")
            }

            if let number {
                Section("Result") {
                    if number.isPrime {
                        Label("\(number) is prime", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    } else {
                        Label("\(number) is not prime", systemImage: "xmark.seal.fill")
                            .foregroundStyle(.red)
                    }
                }
            } else if !input.isEmpty {
                Section {
                    Text("Enter a whole number between 0 and \(UInt64.max).")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Is it prime?")
    }
}

#Preview {
    NavigationStack { PrimeCheckView() }
}
