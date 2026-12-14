// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_matching(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_matching_"
    func own(_ cookies: [HTTPCookie]?) -> [HTTPCookie] {
        (cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }
    defer {
        for cookie in own(storage.cookies) { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }
    storage.cookieAcceptPolicy = .always

    let addresses = [
        ("subpath", "https://www.example.com/a/b"),
        ("insecure", "http://www.example.com/a"),
        ("apex", "https://example.com/"),
        ("sibling_path", "https://www.example.com/ab"),
        ("port", "https://www.example.com:8443/"),
        ("different_host", "https://unrelated.invalid/")
    ]
    let candidates = [
        make(prefix + "host"),
        make(prefix + "path", domain: "www.example.com", path: "/a"),
        make(prefix + "subdomain", domain: ".example.com"),
        make(prefix + "secure", domain: "www.example.com", attributes: [.secure: "TRUE"]),
        make(prefix + "port", domain: "www.example.com", attributes: [.version: "1", .port: "8443"])
    ]
    guard candidates.allSatisfy({ $0 != nil }) else {
        r.record("created", candidates.map { $0 != nil })
        return
    }
    for cookie in candidates.compactMap({ $0 }) { storage.setCookie(cookie) }
    for (label, address) in addresses {
        let found = storage.cookies(for: URL(string: address)!)
        r.record(label, own(found).map { String($0.name.dropFirst(prefix.count)) })
        if label == "different_host" { r.record("no_match_is_nil", found == nil) }
    }
}
