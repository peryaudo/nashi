// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_conformances_UnitPoint(_ r: Recorder) {
    let reference = {
        func check0<T: BitwiseCopyable>(_ type: T.Type) {}
        check0(UnitPoint.self)
        func check1<T: Copyable>(_ type: T.Type) {}
        check1(UnitPoint.self)
        func check2<T: Equatable>(_ type: T.Type) {}
        check2(UnitPoint.self)
        func check3<T: Escapable>(_ type: T.Type) {}
        check3(UnitPoint.self)
        func check4<T: Hashable>(_ type: T.Type) {}
        check4(UnitPoint.self)
        func check5<T: Sendable>(_ type: T.Type) {}
        check5(UnitPoint.self)
        func check6<T: SendableMetatype>(_ type: T.Type) {}
        check6(UnitPoint.self)
    }
    _ = reference
    r.record("compiles", true)
}
