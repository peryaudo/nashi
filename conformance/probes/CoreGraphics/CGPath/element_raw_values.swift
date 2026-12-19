// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_element_raw_values(_ r: Recorder) {
    let types: [CGPathElementType] = [.moveToPoint, .addLineToPoint, .addQuadCurveToPoint, .addCurveToPoint, .closeSubpath]
    r.record("raw", types.map { $0.rawValue })
    r.record("decoded", [Int32(-1), 0, 1, 2, 3, 4, 5, Int32.max].map { CGPathElementType(rawValue: $0).map { Int($0.rawValue) } as Any })
}
