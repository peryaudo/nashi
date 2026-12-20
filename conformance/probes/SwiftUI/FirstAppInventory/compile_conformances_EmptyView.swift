// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_EmptyView(_ r: Recorder) {
    let compile = {
        func require0<T: BitwiseCopyable>(_ type: T.Type) {}
        require0(EmptyView.self)
        func require1<T: Sendable>(_ type: T.Type) {}
        require1(EmptyView.self)
        func require2<T: SendableMetatype>(_ type: T.Type) {}
        require2(EmptyView.self)
        func require3<T: ToolbarContent>(_ type: T.Type) {}
        require3(EmptyView.self)
        func require4<T: View>(_ type: T.Type) {}
        require4(EmptyView.self)
    }
    _ = compile
    r.record("compiles", true)
}
