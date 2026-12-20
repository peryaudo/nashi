// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Path(_ r: Recorder) {
    let compile = {
        func require0<T: Animatable>(_ type: T.Type) {}
        require0(Path.self)
        func require1<T: CustomStringConvertible>(_ type: T.Type) {}
        require1(Path.self)
        func require2<T: Equatable>(_ type: T.Type) {}
        require2(Path.self)
        func require3<T: LosslessStringConvertible>(_ type: T.Type) {}
        require3(Path.self)
        func require4<T: Sendable>(_ type: T.Type) {}
        require4(Path.self)
        func require5<T: SendableMetatype>(_ type: T.Type) {}
        require5(Path.self)
        func require6<T: Shape>(_ type: T.Type) {}
        require6(Path.self)
        func require7<T: View>(_ type: T.Type) {}
        require7(Path.self)
    }
    _ = compile
    r.record("compiles", true)
}
