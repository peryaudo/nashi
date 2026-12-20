// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor
func probe_SwiftUI_WitnessInventory_jade_river(_ r: Recorder) {
    r.record("isNever", ModifiedContent<EmptyView, InventoryModifier>.Body.self == Never.self)
}
