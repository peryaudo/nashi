// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v6_equal_by_userInfo(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v6_equal_by_userInfo.A")
    func note(_ info: [AnyHashable: Any]?) -> Notification { Notification(name: name, object: nil, userInfo: info) }
    r.record("nil_nil", note(nil) == note(nil))
    r.record("nil_empty", note(nil) == note([:]))
    r.record("empty_empty", note([:]) == note([:]))
    r.record("k1_k1", note(["k": 1]) == note(["k": 1]))
    r.record("k1_k2", note(["k": 1]) == note(["k": 2]))
    r.record("k1_j1", note(["k": 1]) == note(["j": 1]))
    r.record("k1_k1j2", note(["k": 1]) == note(["k": 1, "j": 2]))
}
