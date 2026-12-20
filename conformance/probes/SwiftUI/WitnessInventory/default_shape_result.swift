// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryShape: Shape {
    func path(in rect: CGRect) -> Path { Path(rect) }
}

@MainActor
func probe_SwiftUI_WitnessInventory_default_shape_result(_ r: Recorder) {
    r.record("rectangle", String(reflecting: Rectangle.Body.self))
    r.record("roundedRectangle", String(reflecting: RoundedRectangle.Body.self))
    r.record("path", String(reflecting: Path.Body.self))
    r.record("declaredShape", String(reflecting: InventoryShape.Body.self))
}
