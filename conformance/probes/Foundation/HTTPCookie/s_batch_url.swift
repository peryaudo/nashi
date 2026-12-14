// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_batch_url(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_batch_url_"
    func own(_ cookies: [HTTPCookie]?) -> [HTTPCookie] {
        (cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }
    defer {
        for cookie in own(storage.cookies) { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }
    storage.cookieAcceptPolicy = .always

    let request = URL(string: "https://example.com/")!
    guard let cookie = make(prefix + "a", domain: "other.com") else {
        r.record("created", false)
        return
    }
    r.record("policy", storage.cookieAcceptPolicy.rawValue)
    storage.setCookies([cookie], for: request, mainDocumentURL: request)
    r.record("different_host", own(storage.cookies).count)
    for existing in own(storage.cookies) { storage.deleteCookie(existing) }
    storage.setCookies([cookie], for: URL(string: "https://other.com/")!, mainDocumentURL: request)
    r.record("matching_host", own(storage.cookies).count)
}
