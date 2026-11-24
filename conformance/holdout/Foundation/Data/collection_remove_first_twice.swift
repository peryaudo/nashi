// SPDX-License-Identifier: Apache-2.0
// The indexes after two removeFirst() calls and an append.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_remove_first_twice(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.removeFirst()
    d.removeFirst()
    d.append(Data([6]))
    r.record("bounds", [d.startIndex, d.endIndex])
    r.record("bytes", Array(d))
}
