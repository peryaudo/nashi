// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_authorization_options_raw_init(_ r: Recorder) {
    let empty: UNAuthorizationOptions = []
    let pair: UNAuthorizationOptions = [.alert, .sound]
    r.record("empty", empty.rawValue)
    r.record("pair", pair.rawValue)
    r.record("zero", UNAuthorizationOptions(rawValue: 0).rawValue)
    r.record("maximum", UNAuthorizationOptions(rawValue: UInt.max).rawValue)
}
