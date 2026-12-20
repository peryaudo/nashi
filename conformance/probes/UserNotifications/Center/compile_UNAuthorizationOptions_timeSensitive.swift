// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAuthorizationOptions_timeSensitive(_ r: Recorder) {
    let _: () -> UNAuthorizationOptions = { UNAuthorizationOptions.timeSensitive }
    r.record("compiles", true)
}
