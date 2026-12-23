// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAAnimationCalculationMode(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAAnimationCalculationMode.self)
    let _: (String) -> CAAnimationCalculationMode = { CAAnimationCalculationMode(rawValue: $0) }
    let _: [CAAnimationCalculationMode] = [.linear, .discrete, .paced, .cubic, .cubicPaced]
    let _: (CAAnimationCalculationMode) -> String = { $0.rawValue }
    r.record("compiled", true)
}
