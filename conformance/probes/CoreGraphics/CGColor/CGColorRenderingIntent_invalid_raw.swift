// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_CGColorRenderingIntent_invalid_raw(_ r: Recorder) {
    let cases: [CGColorRenderingIntent] = [.defaultIntent, .absoluteColorimetric, .relativeColorimetric, .perceptual, .saturation]
    let raws = cases.map { $0.rawValue }
    let inputs = [raws.min()! - 1, raws.max()! + 1, Int32.min, Int32.max]
    r.record("inputs", inputs)
    r.record("results", inputs.map { CGColorRenderingIntent(rawValue: $0)?.rawValue })
}
