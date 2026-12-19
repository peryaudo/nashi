// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_conformances_UIEdgeInsets(_ r: Recorder) {
    func check0<T: BitwiseCopyable>(_ type: T.Type) {}
    check0(UIEdgeInsets.self)
    func check1<T: Copyable>(_ type: T.Type) {}
    check1(UIEdgeInsets.self)
    func check2<T: Decodable>(_ type: T.Type) {}
    check2(UIEdgeInsets.self)
    func check3<T: Encodable>(_ type: T.Type) {}
    check3(UIEdgeInsets.self)
    func check4<T: Equatable>(_ type: T.Type) {}
    check4(UIEdgeInsets.self)
    func check5<T: Escapable>(_ type: T.Type) {}
    check5(UIEdgeInsets.self)
    func check6<T: Sendable>(_ type: T.Type) {}
    check6(UIEdgeInsets.self)
    func check7<T: SendableMetatype>(_ type: T.Type) {}
    check7(UIEdgeInsets.self)
    r.record("compiled", true)
}
