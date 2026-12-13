// SPDX-License-Identifier: Apache-2.0
// hash of other NSIndexPath shapes.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_other_lengths(_ r: Recorder) {
    r.record("twos", (0...5).map { NSIndexPath(indexes: [Int](repeating: 2, count: $0), length: $0).hash })
    r.record("mixed", [NSIndexPath(indexes: [5, 0, 9], length: 3).hash, NSIndexPath(indexes: [-7], length: 1).hash])
}
