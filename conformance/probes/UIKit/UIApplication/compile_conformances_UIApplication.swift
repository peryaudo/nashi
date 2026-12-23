// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_conformances_UIApplication(_ r: Recorder) {
    func check0<T: CVarArg>(_ type: T.Type) {}
    check0(UIApplication.self)
    func check1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    check1(UIApplication.self)
    func check2<T: CustomStringConvertible>(_ type: T.Type) {}
    check2(UIApplication.self)
    func check3<T: Equatable>(_ type: T.Type) {}
    check3(UIApplication.self)
    func check4<T: Hashable>(_ type: T.Type) {}
    check4(UIApplication.self)
    func check5<T: NSObjectProtocol>(_ type: T.Type) {}
    check5(UIApplication.self)
    func check6<T: Sendable>(_ type: T.Type) {}
    check6(UIApplication.self)
    func check7<T: SendableMetatype>(_ type: T.Type) {}
    check7(UIApplication.self)
    r.record("compiled", true)
}
