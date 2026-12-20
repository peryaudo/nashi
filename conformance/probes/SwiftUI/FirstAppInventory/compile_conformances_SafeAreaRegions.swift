// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_SafeAreaRegions(_ r: Recorder) {
    let compile = {
        func require0<T: BitwiseCopyable>(_ type: T.Type) {}
        require0(SafeAreaRegions.self)
        func require1<T: Equatable>(_ type: T.Type) {}
        require1(SafeAreaRegions.self)
        func require2<T: ExpressibleByArrayLiteral>(_ type: T.Type) {}
        require2(SafeAreaRegions.self)
        func require3<T: OptionSet>(_ type: T.Type) {}
        require3(SafeAreaRegions.self)
        func require4<T: RawRepresentable>(_ type: T.Type) {}
        require4(SafeAreaRegions.self)
        func require5<T: Sendable>(_ type: T.Type) {}
        require5(SafeAreaRegions.self)
        func require6<T: SendableMetatype>(_ type: T.Type) {}
        require6(SafeAreaRegions.self)
        func require7<T: SetAlgebra>(_ type: T.Type) {}
        require7(SafeAreaRegions.self)
    }
    _ = compile
    r.record("compiles", true)
}
