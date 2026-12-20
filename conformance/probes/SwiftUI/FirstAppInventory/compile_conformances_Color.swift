// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Color(_ r: Recorder) {
    let compile = {
        func require0<T: CustomStringConvertible>(_ type: T.Type) {}
        require0(Color.self)
        func require1<T: Equatable>(_ type: T.Type) {}
        require1(Color.self)
        func require2<T: Hashable>(_ type: T.Type) {}
        require2(Color.self)
        func require3<T: Sendable>(_ type: T.Type) {}
        require3(Color.self)
        func require4<T: SendableMetatype>(_ type: T.Type) {}
        require4(Color.self)
        func require5<T: ShapeStyle>(_ type: T.Type) {}
        require5(Color.self)
        func require6<T: View>(_ type: T.Type) {}
        require6(Color.self)
    }
    _ = compile
    r.record("compiles", true)
}
