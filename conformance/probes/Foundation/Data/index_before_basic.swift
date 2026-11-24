// SPDX-License-Identifier: Apache-2.0
// index(before:) is the preceding index.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_before_basic(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("index", d.index(before: 2))
}
