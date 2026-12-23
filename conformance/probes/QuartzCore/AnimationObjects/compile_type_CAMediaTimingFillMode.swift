// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAMediaTimingFillMode(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAMediaTimingFillMode.self)
    let _: (String) -> CAMediaTimingFillMode = { CAMediaTimingFillMode(rawValue: $0) }
    let _: [CAMediaTimingFillMode] = [.removed, .forwards, .backwards, .both]
    let _: (CAMediaTimingFillMode) -> String = { $0.rawValue }
    r.record("compiled", true)
}
