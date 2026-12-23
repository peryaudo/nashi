// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_type_raw_values(_ r: Recorder) {
    let types: [CTLineTruncationType] = [.start, .end, .middle]
    r.record("cases", types.map { Int($0.rawValue) })
    let inputs: [UInt32] = [0, 1, 2, 3, UInt32.max]
    for input in inputs {
        if let value = CTLineTruncationType(rawValue: input) {
            r.record("raw\(input)", Int(value.rawValue))
        } else {
            r.record("raw\(input)", "nil")
        }
    }
}
