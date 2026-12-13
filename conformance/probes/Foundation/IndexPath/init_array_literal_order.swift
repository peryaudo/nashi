// SPDX-License-Identifier: Apache-2.0
// literal initializer keeps order and duplicates.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_init_array_literal_order(_ r: Recorder) {
    let p: IndexPath = [3, 1, 3, 2]
    let q = IndexPath(arrayLiteral: 5, 4)
    r.record("literal", Array(p))
    r.record("explicit", Array(q))
}
