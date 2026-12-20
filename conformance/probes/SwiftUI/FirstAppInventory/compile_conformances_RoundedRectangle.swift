// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_RoundedRectangle(_ r: Recorder) {
    let compile = {
        func require0<T: Animatable>(_ type: T.Type) {}
        require0(RoundedRectangle.self)
        func require1<T: InsettableShape>(_ type: T.Type) {}
        require1(RoundedRectangle.self)
        func require2<T: Sendable>(_ type: T.Type) {}
        require2(RoundedRectangle.self)
        func require3<T: SendableMetatype>(_ type: T.Type) {}
        require3(RoundedRectangle.self)
        func require4<T: Shape>(_ type: T.Type) {}
        require4(RoundedRectangle.self)
        func require5<T: View>(_ type: T.Type) {}
        require5(RoundedRectangle.self)
    }
    _ = compile
    r.record("compiles", true)
}
