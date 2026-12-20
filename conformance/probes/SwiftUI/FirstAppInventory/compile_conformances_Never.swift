// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Never(_ r: Recorder) {
    let compile = {
        func require0<T: View>(_ type: T.Type) {}
        require0(Never.self)
        func require1<T: Scene>(_ type: T.Type) {}
        require1(Never.self)
        func require2<T: ToolbarContent>(_ type: T.Type) {}
        require2(Never.self)
    }
    _ = compile
    r.record("compiles", true)
}
