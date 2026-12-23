// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAFrameRateRange(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & Sendable>(_: T.Type) {}
    require(CAFrameRateRange.self)
    let _: () -> CAFrameRateRange = { CAFrameRateRange() }
    let _: (Float, Float) -> CAFrameRateRange = { CAFrameRateRange(minimum: $0, maximum: $1) }
    let _: (Float, Float, Float?) -> CAFrameRateRange = {
        CAFrameRateRange(minimum: $0, maximum: $1, preferred: $2)
    }
    var value = CAFrameRateRange.default
    value.minimum = 1 as Float
    value.maximum = 2 as Float
    value.preferred = nil as Float?
    r.record("compiled", true)
}
