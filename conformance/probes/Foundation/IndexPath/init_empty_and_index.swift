// SPDX-License-Identifier: Apache-2.0
// init() and init(index:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_init_empty_and_index(_ r: Recorder) {
    let e = IndexPath()
    let o = IndexPath(index: 0)
    let n = IndexPath(index: -3)
    r.record("empty", Array(e))
    r.record("zero", Array(o))
    r.record("negative", Array(n))
}
