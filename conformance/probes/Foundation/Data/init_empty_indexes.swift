// SPDX-License-Identifier: Apache-2.0
// Boundary: the two indexes of an empty buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_empty_indexes(_ r: Recorder) {
    let d = Data()
    r.record("startIndex", d.startIndex)
    r.record("endIndex", d.endIndex)
}
