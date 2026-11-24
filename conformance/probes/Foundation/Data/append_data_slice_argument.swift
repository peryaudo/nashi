// SPDX-License-Identifier: Apache-2.0
// Appending a slice adds only the slice's bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_slice_argument(_ r: Recorder) {
    var d = Data([1])
    let other = Data([10, 20, 30, 40])
    d.append(other[1..<3])
    r.record("bytes", Array(d))
}
