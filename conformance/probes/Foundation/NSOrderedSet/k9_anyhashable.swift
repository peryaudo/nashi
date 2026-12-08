// SPDX-License-Identifier: Apache-2.0
// K: whether AnyHashable(s) builds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k9_anyhashable(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        _ = AnyHashable(s)
    }
    _ = f
    r.record("compiled", true)
}
