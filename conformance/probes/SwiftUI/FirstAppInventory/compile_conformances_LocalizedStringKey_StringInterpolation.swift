// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_LocalizedStringKey_StringInterpolation(_ r: Recorder) {
    let compile = {
        func require0<T: StringInterpolationProtocol>(_ type: T.Type) {}
        require0(LocalizedStringKey.StringInterpolation.self)
    }
    _ = compile
    r.record("compiles", true)
}
