// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import SwiftUI

@SwiftData.Model
private final class InventoryQueryModel {
    var value: Int = 0

    init() {}
}

@MainActor
private struct InventoryQueryView: View {
    @SwiftData.Query var items: [InventoryQueryModel]

    init(query: SwiftData.Query<InventoryQueryModel, [InventoryQueryModel]>) {
        _items = query
    }

    var body: some View { EmptyView() }
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_macro_Query(_ r: Recorder) {
    _ = InventoryQueryView.self
    r.record("compiles", true)
}
