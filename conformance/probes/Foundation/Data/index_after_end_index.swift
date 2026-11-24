// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what index(after:) returns for endIndex.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_after_end_index(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("index", d.index(after: d.endIndex))
}
