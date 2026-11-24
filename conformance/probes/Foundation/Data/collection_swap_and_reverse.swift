// SPDX-License-Identifier: Apache-2.0
// Interaction: swapAt and reverse of MutableCollection.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_swap_and_reverse(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    d.swapAt(0, 3)
    r.record("swapped", Array(d))
    d.reverse()
    r.record("reversed", Array(d))
}
