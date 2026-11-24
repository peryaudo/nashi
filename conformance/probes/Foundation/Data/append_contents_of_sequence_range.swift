// SPDX-License-Identifier: Apache-2.0
// append(contentsOf:) with a sequence that has no contiguous storage.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_sequence_range(_ r: Recorder) {
    var d = Data([1])
    d.append(contentsOf: UInt8(2)...UInt8(5))
    r.record("bytes", Array(d))
}
