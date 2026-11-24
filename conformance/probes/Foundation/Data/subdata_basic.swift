// SPDX-License-Identifier: Apache-2.0
// subdata(in:) copies the bytes of the range.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_basic(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    r.record("bytes", Array(d.subdata(in: 1..<4)))
}
