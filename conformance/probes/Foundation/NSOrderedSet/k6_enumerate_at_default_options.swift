// SPDX-License-Identifier: Apache-2.0
// K: whether s.enumerateObjects(at:) with the options left out is accepted.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k6_enumerate_at_default_options(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        s.enumerateObjects(at: [0]) { _, _, _ in }
    }
    _ = f
    r.record("compiled", true)
}
