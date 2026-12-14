// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class DefaultsNotificationLog_register: @unchecked Sendable {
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

func probe_Foundation_UserDefaults_notification_register(_ r: Recorder) {
    let domain = "nashi.defaults.notification_register"
    let d = UserDefaults.standard
    let standard = UserDefaults.standard
    let key = domain + ".key"
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeObject(forKey: key)
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
    }
    let center = NotificationCenter.default
    let name = UserDefaults.didChangeNotification
    let writerID = ObjectIdentifier(d)
    let standardID = ObjectIdentifier(standard)
    let all = DefaultsNotificationLog_register()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in
        all.append(note, writer: writerID, standard: standardID)
    }
    d.register(defaults: [key: "registered"])
    all.markReturned()
    ProbeRunLoop.turn(2)
    center.removeObserver(token)
    r.record("all", all.snapshot())
}
