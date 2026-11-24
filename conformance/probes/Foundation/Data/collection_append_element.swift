// SPDX-License-Identifier: Apache-2.0
// Interaction: append of one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_append_element(_ r: Recorder) {
    var d = Data([1])
    d.append(2)
    d.append(UInt8(3))
    r.record("bytes", Array(d))
}
