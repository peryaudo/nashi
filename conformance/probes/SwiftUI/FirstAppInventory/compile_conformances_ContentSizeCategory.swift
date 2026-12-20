// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_ContentSizeCategory(_ r: Recorder) {
    let compile = {
        func require0<T: CaseIterable>(_ type: T.Type) {}
        require0(ContentSizeCategory.self)
        func require1<T: Equatable>(_ type: T.Type) {}
        require1(ContentSizeCategory.self)
        func require2<T: Hashable>(_ type: T.Type) {}
        require2(ContentSizeCategory.self)
        func require3<T: Sendable>(_ type: T.Type) {}
        require3(ContentSizeCategory.self)
        func require4<T: SendableMetatype>(_ type: T.Type) {}
        require4(ContentSizeCategory.self)
    }
    _ = compile
    r.record("compiles", true)
}
