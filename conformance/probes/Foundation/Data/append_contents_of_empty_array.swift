// SPDX-License-Identifier: Apache-2.0
// Boundary: append(contentsOf:) with an empty array.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_empty_array(_ r: Recorder) {
    var d = Data([1])
    d.append(contentsOf: [UInt8]())
    r.record("bytes", Array(d))
}
