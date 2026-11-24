// SPDX-License-Identifier: Apache-2.0
// Boundary: the first and the last valid index.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_first_and_last(_ r: Recorder) {
    let d = Data([10, 20, 30])
    r.record("first", d[d.startIndex])
    r.record("last", d[d.endIndex - 1])
}
