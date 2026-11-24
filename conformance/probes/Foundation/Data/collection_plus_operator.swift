// SPDX-License-Identifier: Apache-2.0
// Interaction: + and += of RangeReplaceableCollection.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_plus_operator(_ r: Recorder) {
    var d = Data([1, 2]) + Data([3])
    d += [4, 5] as [UInt8]
    r.record("bytes", Array(d))
}
