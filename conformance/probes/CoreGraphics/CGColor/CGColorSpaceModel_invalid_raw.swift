// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_CGColorSpaceModel_invalid_raw(_ r: Recorder) {
    let cases: [CGColorSpaceModel] = [.unknown, .monochrome, .rgb, .cmyk, .lab, .deviceN, .indexed, .pattern, .XYZ]
    let raws = cases.map { $0.rawValue }
    let inputs = [raws.min()! - 1, raws.max()! + 1, Int32.min, Int32.max]
    r.record("inputs", inputs)
    r.record("results", inputs.map { CGColorSpaceModel(rawValue: $0)?.rawValue })
}
