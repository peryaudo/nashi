// SPDX-License-Identifier: Apache-2.0
// hash of long paths whose large endpoint contributions overlap, other values.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_endpoint_other_values(_ r: Recorder) {
    func hash(_ first: Int, _ last: Int) -> Int {
        var values = [Int](repeating: 0, count: 5)
        values[0] = first
        values[4] = last
        return NSIndexPath(indexes: values, length: 5).hash
    }
    r.record("sameBits", [hash(5 << 30, 0), hash(0, 20), hash(5 << 30, 20)])
    r.record("negative", [hash(-9000, 0), hash(0, -5), hash(-9000, -5)])
}
