// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_typealias_ReferenceType(_ r: Recorder) {
    let type: NSNotification.Type = Notification.ReferenceType.self
    _ = type
    r.record("compiled", true)
}
