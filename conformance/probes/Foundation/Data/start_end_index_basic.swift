// SPDX-License-Identifier: Apache-2.0
// startIndex and endIndex of a whole buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_start_end_index_basic(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    r.record("startIndex", d.startIndex)
    r.record("endIndex", d.endIndex)
}
