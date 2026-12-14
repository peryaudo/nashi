// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_n_batch_settled(_ r: Recorder) {
    final class Deliveries: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0

        func append() {
            lock.lock()
            defer { lock.unlock() }
            count += 1
        }

        func snapshot() -> Int {
            lock.lock()
            defer { lock.unlock() }
            return count
        }
    }

    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    defer { storage.cookieAcceptPolicy = originalPolicy }

    let request = URL(string: "https://example.com/")!
    let cases: [(String, HTTPCookie.AcceptPolicy, [String])] = [
        ("empty", .always, []),
        ("one", .always, ["example.com"]),
        ("two", .always, ["example.com", "example.com"]),
        ("partial", .always, ["example.com", "other.com"]),
        ("partial_two", .always, ["example.com", "other.com", "example.com"]),
        ("refused", .never, ["example.com", "example.com"])
    ]

    for (label, policy, domains) in cases {
        storage.cookieAcceptPolicy = policy
        let prefix = "nashi_n_batch_settled_" + label + "_"
        let cookies = domains.enumerated().compactMap { index, domain in
            HTTPCookie(properties: [.name: prefix + String(index), .value: "1", .domain: domain, .path: "/"])
        }
        guard cookies.count == domains.count else {
            r.record(label + "_created", false)
            continue
        }

        let deliveries = Deliveries()
        let center = NotificationCenter.default
        let token = center.addObserver(forName: .NSHTTPCookieManagerCookiesChanged, object: nil, queue: nil) { note in
            if note.object as AnyObject? === storage { deliveries.append() }
        }
        storage.setCookies(cookies, for: request, mainDocumentURL: request)
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        r.record(label, deliveries.snapshot())
        center.removeObserver(token)

        for cookie in storage.cookies ?? [] where cookie.name.hasPrefix(prefix) {
            storage.deleteCookie(cookie)
        }
        // Let cleanup notifications drain before installing the next observer.
        RunLoop.current.run(until: Date().addingTimeInterval(0.04))
    }
}
