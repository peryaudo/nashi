// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_sorted(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_sorted_"
    func own(_ cookies: [HTTPCookie]?) -> [HTTPCookie] {
        (cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }
    defer {
        for cookie in own(storage.cookies) { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }
    storage.cookieAcceptPolicy = .always

    for (name, value) in [("b", "3"), ("a", "1"), ("c", "2")] {
        guard let cookie = make(prefix + name, value) else {
            r.record("created", false)
            return
        }
        storage.setCookie(cookie)
    }
    let orders = [
        ("name_ascending", [NSSortDescriptor(key: "name", ascending: true)]),
        ("name_descending", [NSSortDescriptor(key: "name", ascending: false)]),
        ("value_ascending", [NSSortDescriptor(key: "value", ascending: true)]),
        ("value_descending", [NSSortDescriptor(key: "value", ascending: false)]),
        ("no_descriptors", [])
    ]
    for (label, order) in orders {
        let names = own(storage.sortedCookies(using: order)).map { String($0.name.dropFirst(prefix.count)) }
        r.record(label, names)
    }
}
