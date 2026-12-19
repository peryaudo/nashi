// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u41_values_cglinecap(_ r: Recorder) {
    let cases: [CGLineCap] = [.butt, .round, .square]
    r.record("raw", cases.map { $0.rawValue })
    r.record("roundTrip", cases.map { CGLineCap(rawValue: $0.rawValue) == $0 })
    let inputs: [Int32] = [0, 1, 2, 3, 4, 5, -1, Int32.max]
    r.record("valid", inputs.map { CGLineCap(rawValue: $0) != nil })
    r.record("returnedRaw", inputs.map { CGLineCap(rawValue: $0)?.rawValue })
}
