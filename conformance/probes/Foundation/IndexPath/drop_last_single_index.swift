// SPDX-License-Identifier: Apache-2.0
// dropLast of one index.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_drop_last_single_index(_ r: Recorder) {
    let p: IndexPath = [7]
    r.record("indexes", Array(p.dropLast()))
    r.record("count", p.dropLast().count)
}
