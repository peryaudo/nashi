// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Edge(_ r: Recorder) {
    let compile = {
        func require0<T: BitwiseCopyable>(_ type: T.Type) {}
        require0(Edge.self)
        func require1<T: CaseIterable>(_ type: T.Type) {}
        require1(Edge.self)
        func require2<T: Equatable>(_ type: T.Type) {}
        require2(Edge.self)
        func require3<T: Hashable>(_ type: T.Type) {}
        require3(Edge.self)
        func require4<T: RawRepresentable>(_ type: T.Type) {}
        require4(Edge.self)
        func require5<T: Sendable>(_ type: T.Type) {}
        require5(Edge.self)
        func require6<T: SendableMetatype>(_ type: T.Type) {}
        require6(Edge.self)
    }
    _ = compile
    r.record("compiles", true)
}
