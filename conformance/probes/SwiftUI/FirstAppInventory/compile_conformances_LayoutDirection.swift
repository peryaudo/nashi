// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_LayoutDirection(_ r: Recorder) {
    let compile = {
        func require0<T: CaseIterable>(_ type: T.Type) {}
        require0(LayoutDirection.self)
        func require1<T: Equatable>(_ type: T.Type) {}
        require1(LayoutDirection.self)
        func require2<T: Hashable>(_ type: T.Type) {}
        require2(LayoutDirection.self)
        func require3<T: Sendable>(_ type: T.Type) {}
        require3(LayoutDirection.self)
        func require4<T: SendableMetatype>(_ type: T.Type) {}
        require4(LayoutDirection.self)
    }
    _ = compile
    r.record("compiles", true)
}
