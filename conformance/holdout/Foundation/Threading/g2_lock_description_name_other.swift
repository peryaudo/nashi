// SPDX-License-Identifier: Apache-2.0
// G2 with other inputs: whether description of each lock class holds another name the probe set.
import Foundation
import ProbeKit

func probe_Foundation_Threading_g2_lock_description_name_other(_ r: Recorder) {
    let name = "probe.Threading.g2.other.name"
    let lock = NSLock()
    lock.name = name
    let recursive = NSRecursiveLock()
    recursive.name = name
    let condition = NSCondition()
    condition.name = name
    r.record("NSLock", lock.description.contains(name))
    r.record("NSRecursiveLock", recursive.description.contains(name))
    r.record("NSCondition", condition.description.contains(name))
}
