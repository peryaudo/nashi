// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryShape: InsettableShape {
    nonisolated func path(in rect: CGRect) -> Path { Path(rect) }
    nonisolated func inset(by amount: CGFloat) -> Self { self }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_InsettableShape(_ r: Recorder) {
    let compile = {
        func check<T: InsettableShape>(_ type: T.Type) { _ = T.InsetShape.self }
        check(InventoryShape.self)
    }
    _ = compile
    r.record("compiles", true)
}
