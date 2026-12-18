// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_CGColorRenderingIntent_equality_hash(_ r: Recorder) {
    let cases: [CGColorRenderingIntent] = [.defaultIntent, .absoluteColorimetric, .relativeColorimetric, .perceptual, .saturation]
    for (index, value) in cases.enumerated() {
        let restored = CGColorRenderingIntent(rawValue: value.rawValue)
        r.record("equal-" + String(index), restored == value)
        r.record("hashEqual-" + String(index), restored?.hashValue == value.hashValue)
    }
    r.record("distinct", Set(cases).count)
}
