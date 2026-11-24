// SPDX-License-Identifier: Apache-2.0
// Interaction: removeAll leaves an empty Data that starts at 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_remove_all(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.removeAll()
    r.record("isEmpty", d.isEmpty)
    r.record("startIndex", d.startIndex)
}
