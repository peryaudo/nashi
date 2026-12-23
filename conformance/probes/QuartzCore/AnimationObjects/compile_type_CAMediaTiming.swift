// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAMediaTiming(_ r: Recorder) {
    func use<T: CAMediaTiming>(_ value: T) {
        var value = value
        value.beginTime = 1 as CFTimeInterval
        value.timeOffset = 1 as CFTimeInterval
        value.repeatCount = 1 as Float
        value.repeatDuration = 1 as CFTimeInterval
        value.duration = 1 as CFTimeInterval
        value.speed = 1 as Float
        value.autoreverses = true
        value.fillMode = CAMediaTimingFillMode.both
    }
    let _: (CABasicAnimation) -> Void = { use($0) }
    r.record("compiled", true)
}
