// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class DefaultsNotificationLog_filtered_variant: @unchecked Sendable {
    private let lock = NSLock()
    private var posts: [[String: String]] = []
    private var returned = false

    func append(_ notification: Notification, writer: ObjectIdentifier, standard: ObjectIdentifier) {
        let sender = (notification.object as? UserDefaults).map(ObjectIdentifier.init)
        lock.lock()
        defer { lock.unlock() }
        posts.append([
            "sender": sender == writer ? "writer" : sender == standard ? "standard"
                : notification.object == nil ? "nil" : "other",
            "beforeReturn": returned ? "false" : "true",
            "userInfo": notification.userInfo == nil ? "nil"
                : notification.userInfo?.isEmpty == true ? "empty" : "populated"
        ])
    }

    func markReturned() {
        lock.lock()
        returned = true
        lock.unlock()
    }

    func snapshot() -> [[String: String]] {
        lock.lock()
        defer { lock.unlock() }
        return posts
    }
}

func probe_Foundation_UserDefaults_notification_filtered_variant(_ r: Recorder) {
    let domain = "nashi.defaults.notification_filtered_variant"
    let d = UserDefaults(suiteName: domain)!
    let standard = UserDefaults.standard
    let key = domain + ".key"
    defer {
        d.removeObject(forKey: key)
    }
    let center = NotificationCenter.default
    let name = UserDefaults.didChangeNotification
    let writerID = ObjectIdentifier(d)
    let standardID = ObjectIdentifier(standard)
    let all = DefaultsNotificationLog_filtered_variant()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in
        all.append(note, writer: writerID, standard: standardID)
    }
    let filtered = DefaultsNotificationLog_filtered_variant()
    let filteredToken = center.addObserver(forName: name, object: standard, queue: nil) { note in
        filtered.append(note, writer: writerID, standard: standardID)
    }
    d.set("alternate", forKey: key)
    all.markReturned()
    filtered.markReturned()
    ProbeRunLoop.turn(2)
    center.removeObserver(token)
    center.removeObserver(filteredToken)
    r.record("all", all.snapshot())
    r.record("standardOnly", filtered.snapshot())
}
