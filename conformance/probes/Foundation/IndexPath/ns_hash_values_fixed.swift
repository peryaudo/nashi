// SPDX-License-Identifier: Apache-2.0
// hash of NSIndexPath objects as numbers.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_values_fixed(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 0), NSIndexPath(index: 1), NSIndexPath(indexes: [1, 2], length: 2)]
    r.record("hash", objs.map { $0.hash })
}
