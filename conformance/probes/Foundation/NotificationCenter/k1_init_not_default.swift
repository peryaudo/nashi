// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k1_init_not_default(_ r: Recorder) {
    let first = NotificationCenter()
    let second = NotificationCenter()
    r.record("new_is_default", first === NotificationCenter.default)
    r.record("second_is_default", second === NotificationCenter.default)
    r.record("two_new_identical", first === second)
}
