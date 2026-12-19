// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_conformances_UIView(_ r: Recorder) {
    func check0<T: CVarArg>(_ type: T.Type) {}
    check0(UIView.self)
    func check1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    check1(UIView.self)
    func check2<T: CustomStringConvertible>(_ type: T.Type) {}
    check2(UIView.self)
    func check3<T: Equatable>(_ type: T.Type) {}
    check3(UIView.self)
    func check4<T: Hashable>(_ type: T.Type) {}
    check4(UIView.self)
    func check5<T: NSObjectProtocol>(_ type: T.Type) {}
    check5(UIView.self)
    r.record("compiled", true)
}
