// SPDX-License-Identifier: Apache-2.0
// Two 200-byte buffers, equal and then differing in the last byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_large(_ r: Recorder) {
    let a = Data((0..<200).map { UInt8($0) })
    var b = Data((0..<200).map { UInt8($0) })
    r.record("equal", a == b)
    b[199] = 0
    r.record("equalAfterChange", a == b)
}
