// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_expired(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_expired_"
    func own(_ cookies: [HTTPCookie]?) -> [HTTPCookie] {
        (cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }
    defer {
        for cookie in own(storage.cookies) { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }
    storage.cookieAcceptPolicy = .always
    guard let cookie = make(prefix + "a", attributes: [.expires: Date(timeIntervalSince1970: 1)]) else {
        r.record("created", false)
        return
    }
    storage.setCookie(cookie)
    r.record("session", cookie.isSessionOnly)
    r.record("stored", own(storage.cookies).count)
}
