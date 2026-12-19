// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_conformances_UIView_SystemAnimation(_ r: Recorder) {
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UIView.SystemAnimation.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UIView.SystemAnimation.self)
    func require2<T: Hashable>(_ type: T.Type) {}
    require2(UIView.SystemAnimation.self)
    func require3<T: RawRepresentable>(_ type: T.Type) {}
    require3(UIView.SystemAnimation.self)
    func require4<T: Sendable>(_ type: T.Type) {}
    require4(UIView.SystemAnimation.self)
    func require5<T: SendableMetatype>(_ type: T.Type) {}
    require5(UIView.SystemAnimation.self)
    r.record("compiled", true)
}
