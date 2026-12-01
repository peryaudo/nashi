// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p11_default_identity(_ r: Recorder) {
    let first = NotificationCenter.default
    let second = NotificationCenter.default
    let own = NotificationCenter()
    r.record("default_twice_identical", first === second)
    r.record("default_eq_own", first == own)
    r.record("default_isEqual_own", first.isEqual(own))
    r.record("own_eq_itself", own == own)
    r.record("own_isEqual_itself", own.isEqual(own))
    r.record("default_eq_itself", first == second)
}
