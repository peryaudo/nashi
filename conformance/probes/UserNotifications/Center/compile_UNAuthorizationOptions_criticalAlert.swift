// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAuthorizationOptions_criticalAlert(_ r: Recorder) {
    let _: () -> UNAuthorizationOptions = { UNAuthorizationOptions.criticalAlert }
    r.record("compiles", true)
}
