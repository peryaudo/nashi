// SPDX-License-Identifier: Apache-2.0
// hash of NSIndexPath objects holding negative and extreme index values.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_signed_extremes(_ r: Recorder) {
    let values = [-1, -2, Int.min, Int.max, Int.max - 1]
    r.record("single", values.map { NSIndexPath(index: $0).hash })
    r.record("pairWithZero", values.map { NSIndexPath(indexes: [0, $0], length: 2).hash })
    r.record("pairFirst", values.map { NSIndexPath(indexes: [$0, 0], length: 2).hash })
}
