// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

@MainActor
func probe_Foundation_NotificationCenterMessages_u14_thermal_state_message(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let name = ProcessInfo.ThermalStateDidChangeMessage.name
        r.record("name", name.rawValue)
        r.record("madeFromBare", ProcessInfo.ThermalStateDidChangeMessage.makeMessage(Notification(name: name)) != nil)
        r.record("madeFromWrongObject", ProcessInfo.ThermalStateDidChangeMessage.makeMessage(Notification(name: name, object: NSObject())) != nil)
        r.record("madeWithUserInfo", ProcessInfo.ThermalStateDidChangeMessage.makeMessage(Notification(name: name, object: nil, userInfo: ["k": 1])) != nil)
        let note = ProcessInfo.ThermalStateDidChangeMessage.makeNotification(ProcessInfo.ThermalStateDidChangeMessage())
        r.record("nameMatches", note.name == name)
        r.record("objectNil", note.object == nil)
        r.record("userInfoNil", note.userInfo == nil)
        r.record("userInfoCount", note.userInfo?.count)
    }
}
