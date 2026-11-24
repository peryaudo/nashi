// SPDX-License-Identifier: Apache-2.0
// append(contentsOf:) with a slice of an array.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_array_slice(_ r: Recorder) {
    var d = Data([1])
    let source: [UInt8] = [5, 6, 7, 8]
    d.append(contentsOf: source[1...2])
    r.record("bytes", Array(d))
}
