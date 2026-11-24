// SPDX-License-Identifier: Apache-2.0
// The generic subscript takes a range over another integer type.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_uint8_bound(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[UInt8(1)..<UInt8(3)]
    r.record("bytes", Array(s))
    r.record("startIndex", s.startIndex)
}
