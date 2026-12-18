// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_peach_orchard_trial(_ r: Recorder) {
    let cases: [CGColorSpaceModel] = [.unknown, .monochrome, .rgb, .cmyk, .lab, .deviceN, .indexed, .pattern, .XYZ]
    let raws = cases.map { $0.rawValue }
    let inputs = [raws.min()! - 2, raws.max()! + 2, Int32.min + 1, Int32.max - 1]
    r.record("inputs", inputs)
    r.record("results", inputs.map { CGColorSpaceModel(rawValue: $0)?.rawValue })
}
