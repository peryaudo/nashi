// SPDX-License-Identifier: Apache-2.0
// index(after:) is the next index.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_after_basic(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("index", d.index(after: 0))
}
