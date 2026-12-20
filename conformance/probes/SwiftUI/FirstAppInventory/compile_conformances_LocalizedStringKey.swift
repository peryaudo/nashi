// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_LocalizedStringKey(_ r: Recorder) {
    let compile = {
        func require0<T: Equatable>(_ type: T.Type) {}
        require0(LocalizedStringKey.self)
        func require1<T: ExpressibleByExtendedGraphemeClusterLiteral>(_ type: T.Type) {}
        require1(LocalizedStringKey.self)
        func require2<T: ExpressibleByStringInterpolation>(_ type: T.Type) {}
        require2(LocalizedStringKey.self)
        func require3<T: ExpressibleByStringLiteral>(_ type: T.Type) {}
        require3(LocalizedStringKey.self)
        func require4<T: ExpressibleByUnicodeScalarLiteral>(_ type: T.Type) {}
        require4(LocalizedStringKey.self)
    }
    _ = compile
    r.record("compiles", true)
}
