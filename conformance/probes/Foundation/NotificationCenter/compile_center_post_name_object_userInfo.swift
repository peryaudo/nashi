// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_post_name_object_userInfo(_ r: Recorder) {
    let f: (NotificationCenter) -> (NSNotification.Name, Any?, [AnyHashable: Any]?) -> Void = NotificationCenter.post(name:object:userInfo:)
    _ = f
    r.record("compiled", true)
}
