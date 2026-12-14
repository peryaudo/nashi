// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_n_other_replace(_ r: Recorder) {

    final class Deliveries: @unchecked Sendable {
        private let lock = NSLock()
        private var entries: [[String: Bool]] = []

        func append(_ notification: Notification, storage: HTTPCookieStorage) {
            lock.lock()
            defer { lock.unlock() }
            entries.append(["object_is_shared": notification.object as AnyObject? === storage,
                            "user_info_is_nil": notification.userInfo == nil])
        }

        func snapshot() -> [[String: Bool]] {
            lock.lock()
            defer { lock.unlock() }
            return entries
        }
    }

    let storage = HTTPCookieStorage.shared
    let initialPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_n_other_replace_"
    func make(_ suffix: String, value: String = "1") -> HTTPCookie? {
        HTTPCookie(properties: [.name: prefix + suffix, .value: value, .domain: "example.com", .path: "/"])
    }
    defer {
        for cookie in storage.cookies ?? [] where cookie.name.hasPrefix(prefix) {
            storage.deleteCookie(cookie)
        }
        storage.cookieAcceptPolicy = initialPolicy
    }
    storage.cookieAcceptPolicy = .always
    guard let original = make("original") else {
        r.record("created", false)
        return
    }
    storage.setCookie(original)
    RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    guard let replacement = make("original", value: "other") else {
        r.record("created", false)
        return
    }
    let name = Notification.Name.NSHTTPCookieManagerCookiesChanged
    let center = NotificationCenter.default
    let deliveries = Deliveries()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { notification in
        deliveries.append(notification, storage: storage)
    }
    defer { center.removeObserver(token) }
    storage.setCookie(replacement)
    r.record("immediate", deliveries.snapshot())
    RunLoop.current.run(until: Date().addingTimeInterval(0.5))
    r.record("after_run_loop", deliveries.snapshot())
}
