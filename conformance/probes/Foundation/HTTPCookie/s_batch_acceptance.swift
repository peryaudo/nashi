// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_batch_acceptance(_ r: Recorder) {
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
        let prefix = "nashi_s_batch_acceptance_" + label + "_"
        let cookies = domains.enumerated().compactMap { index, domain in
            HTTPCookie(properties: [.name: prefix + String(index), .value: "1", .domain: domain, .path: "/"])
        }
        guard cookies.count == domains.count else {
            r.record(label + "_created", false)
            continue
        }

        storage.setCookies(cookies, for: request, mainDocumentURL: request)
        let stored = (storage.cookies ?? []).filter { $0.name.hasPrefix(prefix) }
        r.record(label, stored.map { String($0.name.dropFirst(prefix.count)) }.sorted())
        for cookie in stored { storage.deleteCookie(cookie) }
    }
}
