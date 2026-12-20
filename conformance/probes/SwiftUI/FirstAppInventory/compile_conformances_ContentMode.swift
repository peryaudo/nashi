// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_ContentMode(_ r: Recorder) {
    let compile = {
        func require0<T: BitwiseCopyable>(_ type: T.Type) {}
        require0(ContentMode.self)
        func require1<T: CaseIterable>(_ type: T.Type) {}
        require1(ContentMode.self)
        func require2<T: Equatable>(_ type: T.Type) {}
        require2(ContentMode.self)
        func require3<T: Hashable>(_ type: T.Type) {}
        require3(ContentMode.self)
        func require4<T: Sendable>(_ type: T.Type) {}
        require4(ContentMode.self)
        func require5<T: SendableMetatype>(_ type: T.Type) {}
        require5(ContentMode.self)
    }
    _ = compile
    r.record("compiles", true)
}
