// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryOtherShape: Shape {
    func path(in rect: CGRect) -> Path { Path() }
}

@MainActor
func probe_SwiftUI_WitnessInventory_pine_hollow(_ r: Recorder) {
    r.record("isNever", InventoryOtherShape.Body.self == Never.self)
}
