// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_WindowGroup(_ r: Recorder) {
    let compile = {
        func require0<T: Scene>(_ type: T.Type) {}
        require0(WindowGroup<Text>.self)
    }
    _ = compile
    r.record("compiles", true)
}
