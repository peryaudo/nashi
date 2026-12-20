// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNAuthorizationStatus_denied(_ r: Recorder) {
    let _: () -> UNAuthorizationStatus = { .denied }
    let _: (UNAuthorizationStatus) -> Bool = { status in
        switch status {
        case .denied: return true
        default: return false
        }
    }
    r.record("compiles", true)
}
