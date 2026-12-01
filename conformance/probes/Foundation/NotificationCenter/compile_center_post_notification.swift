// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_post_notification(_ r: Recorder) {
    let f: (NotificationCenter) -> (Notification) -> Void = NotificationCenter.post(_:)
    _ = f
    r.record("compiled", true)
}
