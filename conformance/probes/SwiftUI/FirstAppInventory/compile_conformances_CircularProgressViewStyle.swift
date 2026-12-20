// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_CircularProgressViewStyle(_ r: Recorder) {
    let compile = {
        func require0<T: ProgressViewStyle>(_ type: T.Type) {}
        require0(CircularProgressViewStyle.self)
    }
    _ = compile
    r.record("compiles", true)
}
