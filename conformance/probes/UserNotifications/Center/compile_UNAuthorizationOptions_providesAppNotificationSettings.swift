// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAuthorizationOptions_providesAppNotificationSettings(_ r: Recorder) {
    let _: () -> UNAuthorizationOptions = { UNAuthorizationOptions.providesAppNotificationSettings }
    r.record("compiles", true)
}
