// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNAuthorizationStatus_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UNAuthorizationStatus? = UNAuthorizationStatus.init(rawValue:)
    r.record("compiles", true)
}
