// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_conformances_RadialGradient(_ r: Recorder) {
    let reference = {
        func check0<T: Sendable>(_ type: T.Type) {}
        check0(RadialGradient.self)
        func check1<T: SendableMetatype>(_ type: T.Type) {}
        check1(RadialGradient.self)
        func check2<T: ShapeStyle>(_ type: T.Type) {}
        check2(RadialGradient.self)
        func check3<T: View>(_ type: T.Type) {}
        check3(RadialGradient.self)
    }
    _ = reference
    r.record("compiles", true)
}
