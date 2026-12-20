// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_ForEach(_ r: Recorder) {
    let compile = {
        func require0<T: ToolbarContent>(_ type: T.Type) {}
        require0(ForEach<[Int], Int, ToolbarItem<Void, Text>>.self)
        func require1<T: View>(_ type: T.Type) {}
        require1(ForEach<[Int], Int, Text>.self)
    }
    _ = compile
    r.record("compiles", true)
}
