// SPDX-License-Identifier: Apache-2.0
// Which rows of a form have cells (docs/spec/SwiftUI/List.md, "Cells").
import SwiftUI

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

@main struct CellsApp: App {
    var body: some Scene {
        WindowGroup { Cells() }
    }
}
