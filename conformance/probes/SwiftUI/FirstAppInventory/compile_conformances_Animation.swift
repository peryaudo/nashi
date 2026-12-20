// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Animation(_ r: Recorder) {
    let compile = {
        func require0<T: CustomDebugStringConvertible>(_ type: T.Type) {}
        require0(Animation.self)
        func require1<T: CustomReflectable>(_ type: T.Type) {}
        require1(Animation.self)
        func require2<T: CustomStringConvertible>(_ type: T.Type) {}
        require2(Animation.self)
        func require3<T: Equatable>(_ type: T.Type) {}
        require3(Animation.self)
        func require4<T: Hashable>(_ type: T.Type) {}
        require4(Animation.self)
        func require5<T: Sendable>(_ type: T.Type) {}
        require5(Animation.self)
        func require6<T: SendableMetatype>(_ type: T.Type) {}
        require6(Animation.self)
    }
    _ = compile
    r.record("compiles", true)
}
