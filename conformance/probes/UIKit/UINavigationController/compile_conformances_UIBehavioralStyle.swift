// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_conformances_UIBehavioralStyle(_ r: Recorder) {
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UIBehavioralStyle.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UIBehavioralStyle.self)
    func require2<T: Hashable>(_ type: T.Type) {}
    require2(UIBehavioralStyle.self)
    func require3<T: RawRepresentable>(_ type: T.Type) {}
    require3(UIBehavioralStyle.self)
    func require4<T: Sendable>(_ type: T.Type) {}
    require4(UIBehavioralStyle.self)
    func require5<T: SendableMetatype>(_ type: T.Type) {}
    require5(UIBehavioralStyle.self)
    r.record("compiled", true)
}
