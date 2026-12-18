// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_CGColorRenderingIntent_raw_domain(_ r: Recorder) {
    let cases: [CGColorRenderingIntent] = [.defaultIntent, .absoluteColorimetric, .relativeColorimetric, .perceptual, .saturation]
    r.record("rawValues", cases.map { $0.rawValue })
    r.record("roundTrips", cases.map { CGColorRenderingIntent(rawValue: $0.rawValue) == $0 })
}
