// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Preview(_ r: Recorder) {
    let compile = {
        func require0<T: Sendable>(_ type: T.Type) {}
        require0(Preview.self)
        func require1<T: SendableMetatype>(_ type: T.Type) {}
        require1(Preview.self)
    }
    _ = compile
    r.record("compiles", true)
}
