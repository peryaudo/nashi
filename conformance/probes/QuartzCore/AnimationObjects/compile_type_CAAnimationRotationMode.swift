// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAAnimationRotationMode(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAAnimationRotationMode.self)
    let _: (String) -> CAAnimationRotationMode = { CAAnimationRotationMode(rawValue: $0) }
    let _: [CAAnimationRotationMode] = [.rotateAuto, .rotateAutoReverse]
    let _: (CAAnimationRotationMode) -> String = { $0.rawValue }
    r.record("compiled", true)
}
