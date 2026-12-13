// SPDX-License-Identifier: Apache-2.0
// hash of NSIndexPath objects whose indexes are all zero or all one, by length.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_hash_by_length(_ r: Recorder) {
    r.record("zeros", (0...6).map { NSIndexPath(indexes: [Int](repeating: 0, count: $0), length: $0).hash })
    r.record("ones", (0...6).map { NSIndexPath(indexes: [Int](repeating: 1, count: $0), length: $0).hash })
}
