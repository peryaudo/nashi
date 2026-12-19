// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_conformances_UIView_AutoresizingMask(_ r: Recorder) {
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UIView.AutoresizingMask.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UIView.AutoresizingMask.self)
    func require2<T: ExpressibleByArrayLiteral>(_ type: T.Type) {}
    require2(UIView.AutoresizingMask.self)
    func require3<T: OptionSet>(_ type: T.Type) {}
    require3(UIView.AutoresizingMask.self)
    func require4<T: RawRepresentable>(_ type: T.Type) {}
    require4(UIView.AutoresizingMask.self)
    func require5<T: Sendable>(_ type: T.Type) {}
    require5(UIView.AutoresizingMask.self)
    func require6<T: SendableMetatype>(_ type: T.Type) {}
    require6(UIView.AutoresizingMask.self)
    func require7<T: SetAlgebra>(_ type: T.Type) {}
    require7(UIView.AutoresizingMask.self)
    r.record("compiled", true)
}
