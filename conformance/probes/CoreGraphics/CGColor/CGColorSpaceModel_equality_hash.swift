// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_CGColorSpaceModel_equality_hash(_ r: Recorder) {
    let cases: [CGColorSpaceModel] = [.unknown, .monochrome, .rgb, .cmyk, .lab, .deviceN, .indexed, .pattern, .XYZ]
    for (index, value) in cases.enumerated() {
        let restored = CGColorSpaceModel(rawValue: value.rawValue)
        r.record("equal-" + String(index), restored == value)
        r.record("hashEqual-" + String(index), restored?.hashValue == value.hashValue)
    }
    r.record("distinct", Set(cases).count)
}
