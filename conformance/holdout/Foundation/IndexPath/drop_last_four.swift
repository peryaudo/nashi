// SPDX-License-Identifier: Apache-2.0
// dropLast of four indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_drop_last_four(_ r: Recorder) {
    let p: IndexPath = [9, 8, 7, 6]
    r.record("once", Array(p.dropLast()))
    r.record("twice", Array(p.dropLast().dropLast()))
}
