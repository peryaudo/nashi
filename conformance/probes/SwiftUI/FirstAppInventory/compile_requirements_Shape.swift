// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryShape: Shape { nonisolated func path(in rect: CGRect) -> Path { Path(rect) } }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_Shape(_ r: Recorder) {
    let compile = {
        func check<T: Shape>(_ type: T.Type) { _ = T.self }
        check(InventoryShape.self)
    }
    _ = compile
    r.record("compiles", true)
}
