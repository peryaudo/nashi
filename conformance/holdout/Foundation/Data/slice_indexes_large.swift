// SPDX-License-Identifier: Apache-2.0
// A slice of a 300-byte buffer keeps its bounds as indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_slice_indexes_large(_ r: Recorder) {
    let d = Data((0..<300).map { UInt8($0 % 251) })
    let s = d[100..<260]
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("first", s[s.startIndex])
}
