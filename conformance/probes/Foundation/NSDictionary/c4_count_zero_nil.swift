// SPDX-License-Identifier: Apache-2.0
// C4: init(objects:forKeys:count:) with count 0 and nil for both pointers: the count.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_c4_count_zero_nil(_ r: Recorder) {
    let d = NSDictionary(objects: nil, forKeys: nil, count: 0)
    r.record("count", d.count)
}
