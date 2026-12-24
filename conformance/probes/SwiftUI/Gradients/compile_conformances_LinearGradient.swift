// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_conformances_LinearGradient(_ r: Recorder) {
    let reference = {
        func check0<T: Sendable>(_ type: T.Type) {}
        check0(LinearGradient.self)
        func check1<T: SendableMetatype>(_ type: T.Type) {}
        check1(LinearGradient.self)
        func check2<T: ShapeStyle>(_ type: T.Type) {}
        check2(LinearGradient.self)
        func check3<T: View>(_ type: T.Type) {}
        check3(LinearGradient.self)
    }
    _ = reference
    r.record("compiles", true)
}
