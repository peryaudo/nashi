// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryShape: Shape {
    func path(in rect: CGRect) -> Path { Path(rect) }
}

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_Shape(_ r: Recorder) {
    r.record("isNever", InventoryShape.Body.self == Never.self)
}
