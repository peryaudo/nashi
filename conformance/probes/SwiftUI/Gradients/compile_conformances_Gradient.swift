// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_conformances_Gradient(_ r: Recorder) {
    let reference = {
        func check0<T: Copyable>(_ type: T.Type) {}
        check0(Gradient.self)
        func check1<T: Equatable>(_ type: T.Type) {}
        check1(Gradient.self)
        func check2<T: Escapable>(_ type: T.Type) {}
        check2(Gradient.self)
        func check3<T: Hashable>(_ type: T.Type) {}
        check3(Gradient.self)
        func check4<T: Sendable>(_ type: T.Type) {}
        check4(Gradient.self)
        func check5<T: SendableMetatype>(_ type: T.Type) {}
        check5(Gradient.self)
    }
    _ = reference
    r.record("compiles", true)
}
