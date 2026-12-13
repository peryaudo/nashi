// SPDX-License-Identifier: Apache-2.0
// init(indexes:) from several sequence kinds.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_init_indexes_sequences(_ r: Recorder) {
    let lazySeq = (1...3).lazy.map { $0 * 10 }
    r.record("lazy", Array(IndexPath(indexes: lazySeq)))
    r.record("set", Array(IndexPath(indexes: Set([7]))))
    r.record("stride", Array(IndexPath(indexes: stride(from: 0, to: 10, by: 4))))
    r.record("emptySeq", Array(IndexPath(indexes: EmptyCollection<Int>())))
    r.record("array", Array(IndexPath(indexes: [9, 9, 1])))
}
