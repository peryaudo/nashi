// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Rectangle(_ r: Recorder) {
    let compile = {
        func require0<T: Animatable>(_ type: T.Type) {}
        require0(Rectangle.self)
        func require1<T: BitwiseCopyable>(_ type: T.Type) {}
        require1(Rectangle.self)
        func require2<T: InsettableShape>(_ type: T.Type) {}
        require2(Rectangle.self)
        func require3<T: Sendable>(_ type: T.Type) {}
        require3(Rectangle.self)
        func require4<T: SendableMetatype>(_ type: T.Type) {}
        require4(Rectangle.self)
        func require5<T: Shape>(_ type: T.Type) {}
        require5(Rectangle.self)
        func require6<T: View>(_ type: T.Type) {}
        require6(Rectangle.self)
    }
    _ = compile
    r.record("compiles", true)
}
