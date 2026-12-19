// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u41_values_cgpathdrawingmode(_ r: Recorder) {
    let cases: [CGPathDrawingMode] = [.fill, .eoFill, .stroke, .fillStroke, .eoFillStroke]
    r.record("raw", cases.map { $0.rawValue })
    r.record("roundTrip", cases.map { CGPathDrawingMode(rawValue: $0.rawValue) == $0 })
    let inputs: [Int32] = [0, 1, 2, 3, 4, 5, -1, Int32.max]
    r.record("valid", inputs.map { CGPathDrawingMode(rawValue: $0) != nil })
    r.record("returnedRaw", inputs.map { CGPathDrawingMode(rawValue: $0)?.rawValue })
}
