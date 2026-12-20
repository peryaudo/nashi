// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_HorizontalAlignment(_ r: Recorder) {
    let compile = {
        func require0<T: BitwiseCopyable>(_ type: T.Type) {}
        require0(HorizontalAlignment.self)
        func require1<T: Equatable>(_ type: T.Type) {}
        require1(HorizontalAlignment.self)
        func require2<T: Sendable>(_ type: T.Type) {}
        require2(HorizontalAlignment.self)
        func require3<T: SendableMetatype>(_ type: T.Type) {}
        require3(HorizontalAlignment.self)
    }
    _ = compile
    r.record("compiles", true)
}
