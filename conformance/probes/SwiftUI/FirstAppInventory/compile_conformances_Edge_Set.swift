// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Edge_Set(_ r: Recorder) {
    let compile = {
        func require0<T: BitwiseCopyable>(_ type: T.Type) {}
        require0(Edge.Set.self)
        func require1<T: Equatable>(_ type: T.Type) {}
        require1(Edge.Set.self)
        func require2<T: ExpressibleByArrayLiteral>(_ type: T.Type) {}
        require2(Edge.Set.self)
        func require3<T: OptionSet>(_ type: T.Type) {}
        require3(Edge.Set.self)
        func require4<T: RawRepresentable>(_ type: T.Type) {}
        require4(Edge.Set.self)
        func require5<T: Sendable>(_ type: T.Type) {}
        require5(Edge.Set.self)
        func require6<T: SendableMetatype>(_ type: T.Type) {}
        require6(Edge.Set.self)
        func require7<T: SetAlgebra>(_ type: T.Type) {}
        require7(Edge.Set.self)
    }
    _ = compile
    r.record("compiles", true)
}
