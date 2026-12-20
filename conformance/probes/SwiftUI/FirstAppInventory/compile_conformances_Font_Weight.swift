// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Font_Weight(_ r: Recorder) {
    let compile = {
        func require0<T: BitwiseCopyable>(_ type: T.Type) {}
        require0(Font.Weight.self)
        func require1<T: Equatable>(_ type: T.Type) {}
        require1(Font.Weight.self)
        func require2<T: Hashable>(_ type: T.Type) {}
        require2(Font.Weight.self)
        func require3<T: Sendable>(_ type: T.Type) {}
        require3(Font.Weight.self)
        func require4<T: SendableMetatype>(_ type: T.Type) {}
        require4(Font.Weight.self)
    }
    _ = compile
    r.record("compiles", true)
}
