// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_n_policy_other_changed(_ r: Recorder) {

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
    defer { storage.cookieAcceptPolicy = initialPolicy }
    storage.cookieAcceptPolicy = .always
    RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    let name = Notification.Name.NSHTTPCookieManagerAcceptPolicyChanged
    let center = NotificationCenter.default
    let deliveries = Deliveries()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { notification in
        deliveries.append(notification, storage: storage)
    }
    defer { center.removeObserver(token) }
    storage.cookieAcceptPolicy = .onlyFromMainDocumentDomain
    r.record("immediate", deliveries.snapshot())
    RunLoop.current.run(until: Date().addingTimeInterval(0.5))
    r.record("after_run_loop", deliveries.snapshot())
}
