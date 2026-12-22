// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u3.main") }
}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u3.async") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u3_default_make_functions(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func check<T>(_ key: String, _ note: Notification, _ name: Notification.Name, _ made: T?) {
            r.record(key + "NameIsName", note.name == name)
            r.record(key + "ObjectNil", note.object == nil)
            r.record(key + "UserInfoNil", note.userInfo == nil)
            r.record(key + "UserInfoCount", note.userInfo?.count)
            r.record(key + "MessageNil", made == nil)
        }
        let main = Mm.makeNotification(Mm())
        check("main", main, Mm.name, Mm.makeMessage(Notification(name: Mm.name)))
        let later = Am.makeNotification(Am())
        check("async", later, Am.name, Am.makeMessage(Notification(name: Am.name)))
    }
}
