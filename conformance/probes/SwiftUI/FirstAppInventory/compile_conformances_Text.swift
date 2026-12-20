// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Text(_ r: Recorder) {
    let compile = {
        func require0<T: Equatable>(_ type: T.Type) {}
        require0(Text.self)
        func require1<T: Sendable>(_ type: T.Type) {}
        require1(Text.self)
        func require2<T: SendableMetatype>(_ type: T.Type) {}
        require2(Text.self)
        func require3<T: View>(_ type: T.Type) {}
        require3(Text.self)
    }
    _ = compile
    r.record("compiles", true)
}
