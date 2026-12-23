// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CATransitionType(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(CATransitionType.self)
    let _: (String) -> CATransitionType = { CATransitionType(rawValue: $0) }
    let _: [CATransitionType] = [.fade, .moveIn, .push, .reveal]
    let _: (CATransitionType) -> String = { $0.rawValue }
    r.record("compiled", true)
}
