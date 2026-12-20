// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNAuthorizationOptions_provisional(_ r: Recorder) {
    let _: () -> UNAuthorizationOptions = { UNAuthorizationOptions.provisional }
    r.record("compiles", true)
}
