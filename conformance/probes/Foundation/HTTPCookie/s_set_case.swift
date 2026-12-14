// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_set_case(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_set_case_"
    func own(_ cookies: [HTTPCookie]?) -> [HTTPCookie] {
        (cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }
    defer {
        for cookie in own(storage.cookies) { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }
    storage.cookieAcceptPolicy = .always
    guard let first = make(prefix + "a"), let second = make(prefix + "a", "2", domain: "Example.COM") else {
        r.record("created", false)
        return
    }
    storage.setCookie(first)
    r.record("first", own(storage.cookies).map(\.value))
    storage.setCookie(second)
    r.record("second", own(storage.cookies).map(\.value).sorted())
}
