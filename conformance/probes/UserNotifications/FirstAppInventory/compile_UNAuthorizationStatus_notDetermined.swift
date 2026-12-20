// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNAuthorizationStatus_notDetermined(_ r: Recorder) {
    let _: () -> UNAuthorizationStatus = { .notDetermined }
    let _: (UNAuthorizationStatus) -> Bool = { status in
        switch status {
        case .notDetermined: return true
        default: return false
        }
    }
    r.record("compiles", true)
}
