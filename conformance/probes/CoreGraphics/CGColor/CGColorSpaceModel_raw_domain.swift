// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_CGColorSpaceModel_raw_domain(_ r: Recorder) {
    let cases: [CGColorSpaceModel] = [.unknown, .monochrome, .rgb, .cmyk, .lab, .deviceN, .indexed, .pattern, .XYZ]
    r.record("rawValues", cases.map { $0.rawValue })
    r.record("roundTrips", cases.map { CGColorSpaceModel(rawValue: $0.rawValue) == $0 })
}
