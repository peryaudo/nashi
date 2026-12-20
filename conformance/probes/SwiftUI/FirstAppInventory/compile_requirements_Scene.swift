// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryScene: Scene { var body: WindowGroup<Text> { WindowGroup { Text("Scene") } } }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_Scene(_ r: Recorder) {
    let compile = {
        func check<T: Scene>(_ type: T.Type) { _ = T.Body.self }
        check(InventoryScene.self)
    }
    _ = compile
    r.record("compiles", true)
}
