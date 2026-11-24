// SPDX-License-Identifier: Apache-2.0
// Interaction: a reversed view of the data's own bytes as replacement.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_reversed(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    let source: [UInt8] = [1, 2, 3, 4]
    let backwards: ReversedCollection<[UInt8]> = source.reversed()
    d.replaceSubrange(0..<4, with: backwards)
    r.record("bytes", Array(d))
}
