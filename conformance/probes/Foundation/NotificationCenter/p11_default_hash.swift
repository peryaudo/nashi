// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p11_default_hash(_ r: Recorder) {
    let first = NotificationCenter.default
    let second = NotificationCenter.default
    let own = NotificationCenter()
    r.record("default_hash_twice_equal", first.hash == second.hash)
    r.record("default_hashValue_equals_hash", first.hashValue == first.hash)
    r.record("own_hash_twice_equal", own.hash == own.hash)
    r.record("set_count_default_twice_and_own", Set([first, second, own]).count)
}
