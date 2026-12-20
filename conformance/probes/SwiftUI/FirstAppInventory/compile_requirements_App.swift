// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryApp: App { init() {}
    var body: WindowGroup<Text> { WindowGroup { Text("App") } }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_App(_ r: Recorder) {
    let compile = {
        @MainActor func check<T: App>(_ type: T.Type) { _ = T.Body.self; _ = T.init() }
        check(InventoryApp.self)
    }
    _ = compile
    r.record("compiles", true)
}
