// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_nsnotification_init_name_object_userInfo(_ r: Recorder) {
    let f: (NSNotification.Name, Any?, [AnyHashable: Any]?) -> NSNotification = NSNotification.init(name:object:userInfo:)
    _ = f
    r.record("compiled", true)
}
