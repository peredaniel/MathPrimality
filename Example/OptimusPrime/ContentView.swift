//  Copyright © 2026 Pedro Daniel Prieto Martínez. Distributed under MIT License.

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        PrimeCheckView()
                    } label: {
                        Label("Is it prime?", systemImage: "checkmark.seal")
                    }
                    NavigationLink {
                        NthPrimeView()
                    } label: {
                        Label("Find the n-th prime", systemImage: "number")
                    }
                    NavigationLink {
                        PrimesInRangeView()
                    } label: {
                        Label("Primes in a range", systemImage: "list.number")
                    }
                } footer: {
                    Text("Powered by the MathPrimality package: Miller–Rabin and the sieve of Eratosthenes.")
                }
            }
            .navigationTitle("Optimus Prime")
        }
    }
}

#Preview {
    ContentView()
}
