// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_ToolbarItem(_ r: Recorder) {
    let compile = {
        func require0<T: Identifiable>(_ type: T.Type) {}
        require0(ToolbarItem<String, Text>.self)
        func require1<T: ToolbarContent>(_ type: T.Type) {}
        require1(ToolbarItem<String, Text>.self)
    }
    _ = compile
    r.record("compiles", true)
}
