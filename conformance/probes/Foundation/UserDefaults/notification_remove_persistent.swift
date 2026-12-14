// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class DefaultsNotificationLog_remove_persistent: @unchecked Sendable {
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

func probe_Foundation_UserDefaults_notification_remove_persistent(_ r: Recorder) {
    let domain = "nashi.defaults.notification_remove_persistent"
    let d = UserDefaults.standard
    let standard = UserDefaults.standard
    let key = domain + ".key"
    defer {
        d.removeObject(forKey: key)
        d.removePersistentDomain(forName: domain)
    }
    d.setPersistentDomain([key: "persistent"], forName: domain)
    let center = NotificationCenter.default
    let name = UserDefaults.didChangeNotification
    let writerID = ObjectIdentifier(d)
    let standardID = ObjectIdentifier(standard)
    let all = DefaultsNotificationLog_remove_persistent()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in
        all.append(note, writer: writerID, standard: standardID)
    }
    d.removePersistentDomain(forName: domain)
    all.markReturned()
    ProbeRunLoop.turn(2)
    center.removeObserver(token)
    r.record("all", all.snapshot())
}
