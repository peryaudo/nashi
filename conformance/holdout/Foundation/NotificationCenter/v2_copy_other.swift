// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v2_copy_other(_ r: Recorder) {
    let original = Notification(name: Notification.Name("probe.NotificationCenter.v2_copy_other.A"), object: nil, userInfo: ["k": 1, "m": 4])
    var copy = original
    copy.name = Notification.Name("probe.NotificationCenter.v2_copy_other.B")
    copy.userInfo?["k"] = 2
    copy.userInfo?["m"] = nil
    r.record("original_name", original.name.rawValue)
    r.record("original_userInfo_count", original.userInfo?.count ?? -1)
    r.record("original_k", original.userInfo?["k"] as? Int ?? -1)
    r.record("copy_name", copy.name.rawValue)
    r.record("copy_userInfo_count", copy.userInfo?.count ?? -1)
    r.record("copy_k", copy.userInfo?["k"] as? Int ?? -1)
}
