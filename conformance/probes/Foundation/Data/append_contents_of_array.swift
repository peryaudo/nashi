// SPDX-License-Identifier: Apache-2.0
// append(contentsOf:) with an array of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_array(_ r: Recorder) {
    var d = Data([1])
    d.append(contentsOf: [2, 3] as [UInt8])
    r.record("bytes", Array(d))
}
