// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryShape: Shape {
    func path(in rect: CGRect) -> Path { Path(rect) }
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Shape_body(_ r: Recorder) {
    func check<S: Shape>(_ type: S.Type) {
        let reference: @MainActor (S) -> S.Body = { $0.body }
        _ = reference
    }
    check(InventoryShape.self)
    r.record("compiles", true)
}
