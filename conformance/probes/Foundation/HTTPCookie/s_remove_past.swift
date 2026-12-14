// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_remove_past(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_remove_past_"
    func own(_ cookies: [HTTPCookie]?) -> [HTTPCookie] {
        (cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }
    defer {
        for cookie in own(storage.cookies) { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }
    storage.cookieAcceptPolicy = .always

    // The API affects the entire shared store. A past cutoff requires an empty initial store.
    guard (storage.cookies ?? []).allSatisfy({ $0.name.hasPrefix(prefix) }) else {
        r.record("isolated_store", false)
        return
    }
    guard let first = make(prefix + "first"), let second = make(prefix + "second") else {
        r.record("created", false)
        return
    }
    storage.setCookie(first)
    let cutoff = Date.distantPast
    storage.setCookie(second)
    r.record("before", own(storage.cookies).map { String($0.name.dropFirst(prefix.count)) }.sorted())
    storage.removeCookies(since: cutoff)
    r.record("after", own(storage.cookies).map { String($0.name.dropFirst(prefix.count)) }.sorted())
}
