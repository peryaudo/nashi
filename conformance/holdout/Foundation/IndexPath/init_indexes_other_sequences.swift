// SPDX-License-Identifier: Apache-2.0
// init(indexes:) from other sequences.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_init_indexes_other_sequences(_ r: Recorder) {
    r.record("reversed", Array(IndexPath(indexes: (1...4).reversed())))
    r.record("filtered", Array(IndexPath(indexes: [1, 2, 3, 4, 5].filter { $0 % 2 == 1 })))
    r.record("slice", Array(IndexPath(indexes: [1, 2, 3, 4][1...2])))
}
