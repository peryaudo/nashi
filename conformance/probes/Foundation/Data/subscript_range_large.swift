// SPDX-License-Identifier: Apache-2.0
// A slice of a 200-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_large(_ r: Recorder) {
    let d = Data((0..<200).map { UInt8($0) })
    let s = d[100..<150]
    r.record("count", s.count)
    r.record("first", s[s.startIndex])
    r.record("last", s[s.endIndex - 1])
}
