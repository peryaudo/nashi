// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_EdgeInsets(_ r: Recorder) {
    let compile = {
        func require0<T: Animatable>(_ type: T.Type) {}
        require0(EdgeInsets.self)
        func require1<T: BitwiseCopyable>(_ type: T.Type) {}
        require1(EdgeInsets.self)
        func require2<T: Equatable>(_ type: T.Type) {}
        require2(EdgeInsets.self)
        func require3<T: Sendable>(_ type: T.Type) {}
        require3(EdgeInsets.self)
        func require4<T: SendableMetatype>(_ type: T.Type) {}
        require4(EdgeInsets.self)
    }
    _ = compile
    r.record("compiles", true)
}
