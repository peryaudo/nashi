// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import SwiftData
import ProbeKit

@MainActor
private func inventoryEmptyViewModelContainer(_ view: EmptyView, _ container: ModelContainer) -> some View {
    view.modelContainer(container)
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_View_modelContainer_EmptyView(_ r: Recorder) {
    _ = inventoryEmptyViewModelContainer
    r.record("compiles", true)
}
