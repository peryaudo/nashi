// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_encode_with(_ r: Recorder) {
    let _: (UNNotificationSettings, NSCoder) -> Void = { $0.encode(with: $1) }
    r.record("compiles", true)
}
