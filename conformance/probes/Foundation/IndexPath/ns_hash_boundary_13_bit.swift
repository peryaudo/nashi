// SPDX-License-Identifier: Apache-2.0
// hash with indexes around 8191, 8192, 8193 at each position of lengths 2 and 3.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_boundary_13_bit(_ r: Recorder) {
    let values = [8190, 8191, 8192, 8193, 16383, 16384]
    r.record("single", values.map { NSIndexPath(index: $0).hash })
    r.record("firstOfTwo", values.map { NSIndexPath(indexes: [$0, 0], length: 2).hash })
    r.record("lastOfTwo", values.map { NSIndexPath(indexes: [0, $0], length: 2).hash })
    r.record("middleOfThree", values.map { NSIndexPath(indexes: [0, $0, 0], length: 3).hash })
}
