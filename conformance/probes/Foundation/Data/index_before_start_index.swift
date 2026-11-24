// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what index(before:) returns for startIndex.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_before_start_index(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("index", d.index(before: d.startIndex))
}
