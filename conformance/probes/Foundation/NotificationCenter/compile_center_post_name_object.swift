// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_post_name_object(_ r: Recorder) {
    let f: (NotificationCenter) -> (NSNotification.Name, Any?) -> Void = NotificationCenter.post(name:object:)
    _ = f
    r.record("compiled", true)
}
