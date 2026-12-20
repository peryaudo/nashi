// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryEquatable: View, Equatable {
    var body: some View { EmptyView() }
}

@MainActor
func probe_SwiftUI_WitnessInventory_birch_grove(_ r: Recorder) {
    r.record("isNever", EquatableView<InventoryEquatable>.Body.self == Never.self)
}
