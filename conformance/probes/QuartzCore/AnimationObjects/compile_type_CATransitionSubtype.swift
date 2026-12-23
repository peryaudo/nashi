// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CATransitionSubtype(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(CATransitionSubtype.self)
    let _: (String) -> CATransitionSubtype = { CATransitionSubtype(rawValue: $0) }
    let _: [CATransitionSubtype] = [.fromRight, .fromLeft, .fromTop, .fromBottom]
    let _: (CATransitionSubtype) -> String = { $0.rawValue }
    r.record("compiled", true)
}
