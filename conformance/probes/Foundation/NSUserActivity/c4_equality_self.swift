// SPDX-License-Identifier: Apache-2.0
// U-C4: an activity against itself and after its title changes.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c4_equality_self(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let hash = a.hash
    let value = a.hashValue
    a.title = "changed"
    r.record("equal", a == a)
    r.record("is_equal", a.isEqual(a))
    r.record("hash_stable", a.hash == hash)
    r.record("hash_value_stable", a.hashValue == value)
    r.record("is_equal_nil", a.isEqual(nil))
}
