// SPDX-License-Identifier: Apache-2.0
// A slice is read with the indexes of its parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_in_slice(_ r: Recorder) {
    let d = Data([10, 20, 30, 40, 50])
    let s = d[2..<5]
    r.record("at2", s[2])
    r.record("at4", s[4])
}
