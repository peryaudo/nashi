// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_lilac_thicket_trial(_ r: Recorder) {
    let cases: [CGColorRenderingIntent] = [.defaultIntent, .absoluteColorimetric, .relativeColorimetric, .perceptual, .saturation]
    let raws = cases.map { $0.rawValue }
    let inputs = [raws.min()! - 2, raws.max()! + 2, Int32.min + 1, Int32.max - 1]
    r.record("inputs", inputs)
    r.record("results", inputs.map { CGColorRenderingIntent(rawValue: $0)?.rawValue })
}
