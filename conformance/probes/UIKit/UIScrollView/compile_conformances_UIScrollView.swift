// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_conformances_UIScrollView(_ r: Recorder) {
    func check0<T: CVarArg>(_ type: T.Type) {}
    check0(UIScrollView.self)
    func check1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    check1(UIScrollView.self)
    func check2<T: CustomStringConvertible>(_ type: T.Type) {}
    check2(UIScrollView.self)
    func check3<T: Equatable>(_ type: T.Type) {}
    check3(UIScrollView.self)
    func check4<T: Hashable>(_ type: T.Type) {}
    check4(UIScrollView.self)
    func check5<T: NSCoding>(_ type: T.Type) {}
    check5(UIScrollView.self)
    func check6<T: NSObjectProtocol>(_ type: T.Type) {}
    check6(UIScrollView.self)
    func check7<T: Sendable>(_ type: T.Type) {}
    check7(UIScrollView.self)
    func check8<T: SendableMetatype>(_ type: T.Type) {}
    check8(UIScrollView.self)
    r.record("compiled", true)
}
