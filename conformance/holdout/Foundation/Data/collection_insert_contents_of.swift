// SPDX-License-Identifier: Apache-2.0
// insert(contentsOf:at:) of RangeReplaceableCollection.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_insert_contents_of(_ r: Recorder) {
    var d = Data([1, 5])
    d.insert(contentsOf: [2, 3, 4] as [UInt8], at: 1)
    r.record("bytes", Array(d))
}
