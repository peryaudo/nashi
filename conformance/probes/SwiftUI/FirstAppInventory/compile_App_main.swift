// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor private struct InventoryApp: App { var body: some Scene { WindowGroup { Text("App") } } }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_App_main(_ r: Recorder) {
    func reference<A: App>(_ type: A.Type) { A.main() }
    _ = reference as (InventoryApp.Type) -> Void
    r.record("compiles", true)
}
