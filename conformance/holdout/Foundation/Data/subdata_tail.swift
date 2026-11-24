// SPDX-License-Identifier: Apache-2.0
// subdata(in:) for the last bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_tail(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d.subdata(in: 3..<5)
    r.record("bytes", Array(s))
    r.record("startIndex", s.startIndex)
}
