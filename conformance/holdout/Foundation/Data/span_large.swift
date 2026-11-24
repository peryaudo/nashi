// SPDX-License-Identifier: Apache-2.0
// The span of a 300-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_span_large(_ r: Recorder) {
    let d = Data((0..<300).map { UInt8($0 % 256) })
    let s = d.span
    r.record("count", s.count)
    r.record("at299", s[299])
}
