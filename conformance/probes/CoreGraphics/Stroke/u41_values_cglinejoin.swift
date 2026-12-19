// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u41_values_cglinejoin(_ r: Recorder) {
    let cases: [CGLineJoin] = [.miter, .round, .bevel]
    r.record("raw", cases.map { $0.rawValue })
    r.record("roundTrip", cases.map { CGLineJoin(rawValue: $0.rawValue) == $0 })
    let inputs: [Int32] = [0, 1, 2, 3, 4, 5, -1, Int32.max]
    r.record("valid", inputs.map { CGLineJoin(rawValue: $0) != nil })
    r.record("returnedRaw", inputs.map { CGLineJoin(rawValue: $0)?.rawValue })
}
