// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_State(_ r: Recorder) {
    let compile = {
        func require0<T: DynamicProperty>(_ type: T.Type) {}
        require0(State<Int>.self)
        func require1<T: Sendable>(_ type: T.Type) {}
        require1(State<Int>.self)
        func require2<T: SendableMetatype>(_ type: T.Type) {}
        require2(State<Int>.self)
    }
    _ = compile
    r.record("compiles", true)
}
