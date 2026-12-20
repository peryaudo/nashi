// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

struct WitnessInventoryDefaultShape: Shape {
    func path(in rect: CGRect) -> Path { Path(rect) }
}

@MainActor
func probe_SwiftUI_WitnessInventory_default_shape_type_names(_ r: Recorder) {
    r.record("rectangle", String(describing: Rectangle.Body.self))
    r.record("roundedRectangle", String(describing: RoundedRectangle.Body.self))
    r.record("path", String(describing: Path.Body.self))
    r.record("declaredShape", String(describing: WitnessInventoryDefaultShape.Body.self))
}
