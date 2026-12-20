// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNAuthorizationStatus_rawValue(_ r: Recorder) {
    let _: (UNAuthorizationStatus) -> Int = { value in value.rawValue }
    r.record("compiles", true)
}
