// SPDX-License-Identifier: Apache-2.0
// Which rows of a form or a list have cells and appear (docs/spec/SwiftUI/List.md, "Cells").
import SwiftUI
import Foundation

struct Cells: View {
    var body: some View {
        Form {
            ForEach(0..<40) { index in
                // A conditional row is built with the form, not when it comes into sight.
                if index >= 0 {
                    Text("Row \(index)")
                } else {
                    Button("Row") {}
                }
            }
        }
    }
}

/// A list under another view in a stack, whose rows say when they appear.
struct Stacked: View {
    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 44)
            List(0..<40, id: \.self) { index in
                Text("Row \(index)")
                    .onAppear {
                        print("appear \(index)")
                        // The session is ended by a signal, which would lose a buffered line.
                        fflush(nil)
                    }
            }
        }
    }
}

@main struct CellsApp: App {
    var body: some Scene {
        WindowGroup {
            if CommandLine.arguments.contains("stacked") { Stacked() } else { Cells() }
        }
    }
}
