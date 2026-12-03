// SPDX-License-Identifier: Apache-2.0
// L1: name of a new NSRecursiveLock: nil or a string; then a name set and read back, and nil set
// and read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_l1_name_recursive(_ r: Recorder) {
    func shown(_ s: String?) -> String? {
        guard let s else { return nil }
        return s.contains("0x") ? "<contains 0x>" : s
    }
    let lock = NSRecursiveLock()
    r.record("default_is_nil", lock.name == nil)
    r.record("default", shown(lock.name))
    lock.name = "probe.lock"
    r.record("after_set", lock.name)
    lock.name = nil
    r.record("after_nil_is_nil", lock.name == nil)
    r.record("after_nil", shown(lock.name))
}
