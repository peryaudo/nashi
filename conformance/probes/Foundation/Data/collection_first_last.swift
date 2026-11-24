// SPDX-License-Identifier: Apache-2.0
// Interaction: first, last, and isEmpty of Collection.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_first_last(_ r: Recorder) {
    let d = Data([4, 5, 6])
    r.record("first", d.first)
    r.record("last", d.last)
    r.record("emptyFirst", Data().first)
}
