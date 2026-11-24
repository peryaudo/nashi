// SPDX-License-Identifier: Apache-2.0
// The indexes after removeFirst(2) and removeLast(1).
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_remove_first_k(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.removeFirst(2)
    d.removeLast(1)
    r.record("bounds", [d.startIndex, d.endIndex])
    r.record("bytes", Array(d))
}
