// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_PreviewTrait(_ r: Recorder) {
    let compile = {
        func require0<T: Sendable>(_ type: T.Type) {}
        require0(PreviewTrait<Preview.ViewTraits>.self)
        func require1<T: SendableMetatype>(_ type: T.Type) {}
        require1(PreviewTrait<Preview.ViewTraits>.self)
    }
    _ = compile
    r.record("compiles", true)
}
