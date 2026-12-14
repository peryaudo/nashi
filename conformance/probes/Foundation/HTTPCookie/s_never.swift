// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_never(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_never_"
    func own(_ cookies: [HTTPCookie]?) -> [HTTPCookie] {
        (cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }
    defer {
        for cookie in own(storage.cookies) { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }
    storage.cookieAcceptPolicy = .never

    guard let cookie = make(prefix + "a") else {
        r.record("created", false)
        return
    }
    let url = URL(string: "https://example.com/")!
    r.record("policy", storage.cookieAcceptPolicy.rawValue)
    storage.setCookie(cookie)
    r.record("single", own(storage.cookies).count)
    for existing in own(storage.cookies) { storage.deleteCookie(existing) }
    storage.setCookies([cookie], for: url, mainDocumentURL: url)
    r.record("batch", own(storage.cookies).count)
}
