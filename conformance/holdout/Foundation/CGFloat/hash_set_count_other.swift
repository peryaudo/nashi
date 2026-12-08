// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_set_count_other(_ r: Recorder) {
    r.record("count", Set<CGFloat>([0.5, 0.25 + 0.25, -0.0, 0, 1e10]).count)
}
