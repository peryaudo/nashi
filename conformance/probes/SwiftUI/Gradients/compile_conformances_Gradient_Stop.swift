// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_conformances_Gradient_Stop(_ r: Recorder) {
    let reference = {
        func check0<T: Equatable>(_ type: T.Type) {}
        check0(Gradient.Stop.self)
        func check1<T: Hashable>(_ type: T.Type) {}
        check1(Gradient.Stop.self)
        func check2<T: Sendable>(_ type: T.Type) {}
        check2(Gradient.Stop.self)
        func check3<T: SendableMetatype>(_ type: T.Type) {}
        check3(Gradient.Stop.self)
    }
    _ = reference
    r.record("compiles", true)
}
