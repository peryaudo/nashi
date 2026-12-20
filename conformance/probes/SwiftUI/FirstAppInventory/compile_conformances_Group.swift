// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Group(_ r: Recorder) {
    let compile = {
        func require0<T: Scene>(_ type: T.Type) {}
        require0(Group<WindowGroup<Text>>.self)
        func require1<T: ToolbarContent>(_ type: T.Type) {}
        require1(Group<ToolbarItem<Void, Text>>.self)
        func require2<T: View>(_ type: T.Type) {}
        require2(Group<Text>.self)
    }
    _ = compile
    r.record("compiles", true)
}
