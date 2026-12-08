// SPDX-License-Identifier: Apache-2.0
// A Set of CGFloat drops duplicates.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_set_count(_ r: Recorder) {
    r.record("count", Set<CGFloat>([1, 2, 3, 1, 2.0, 3.5]).count)
}
