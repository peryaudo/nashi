// SPDX-License-Identifier: Apache-2.0
// An app of the item SwiftUI/ListCells: which cells a list has, hides and uses again as a finger scrolls it.
// The log says which rows the app sees appear and disappear.
import SwiftUI

struct CellsList: View {
    var body: some View {
        List(0..<48, id: \.self) { index in
            Text("Row \(index)")
                .onAppear { print("Cells: appear \(index)") }
                .onDisappear { print("Cells: disappear \(index)") }
        }
    }
}

struct ListCellsApp: App {
    var body: some Scene {
        WindowGroup { CellsList() }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
ListCellsApp.main()
