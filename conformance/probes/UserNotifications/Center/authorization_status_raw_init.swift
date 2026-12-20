// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_authorization_status_raw_init(_ r: Recorder) {
    let cases: [(UNAuthorizationStatus, String)] = [(.notDetermined, "notDetermined"), (.denied, "denied"), (.authorized, "authorized"), (.provisional, "provisional"), (.ephemeral, "ephemeral")]
    for input in Array(-1...5) + [10] {
        let value = UNAuthorizationStatus(rawValue: input)
        r.record("case_\(input)", value.map { item in cases.first(where: { $0.0 == item })?.1 ?? "unknown" })
        r.record("raw_\(input)", value?.rawValue)
    }
}
