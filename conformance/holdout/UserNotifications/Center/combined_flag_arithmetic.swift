// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_combined_flag_arithmetic(_ r: Recorder) {
    let pair: UNAuthorizationOptions = [.badge, .sound]
    r.record("pair", pair.rawValue)
    r.record("unknown_bits", UNAuthorizationOptions(rawValue: UInt.max - 1).rawValue)
}
