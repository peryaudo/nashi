// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_main_document_ipv6(_ r: Recorder) {
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    defer { storage.cookieAcceptPolicy = originalPolicy }

    let hosts = [
        ("documentation", "2001:db8::1", "2001:0db8:0:0:0:0:0:1", "2001:db8::2"),
        ("loopback", "::1", "0:0:0:0:0:0:0:1", "::2"),
        ("mapped", "::ffff:192.0.2.1", "::ffff:c000:201", "::ffff:192.0.2.2")
    ]
    for (hostLabel, host, alternateHost, otherHost) in hosts {
        let request = URL(string: "https://[" + host + "]/")!
        let documents = [
            ("same_host", request),
            ("alternate_spelling", URL(string: "https://[" + alternateHost + "]/")!),
            ("other_host", URL(string: "https://[" + otherHost + "]/")!)
        ]
        for form in ["bare_domain", "bracketed_domain", "origin", "response"] {
            let name = "nashi_s_main_document_ipv6_" + hostLabel + "_" + form
            var properties: [HTTPCookiePropertyKey: Any] = [
                .name: name, .value: "1", .path: "/"
            ]
            let cookie: HTTPCookie?
            switch form {
            case "bare_domain":
                properties[.domain] = host
                cookie = HTTPCookie(properties: properties)
            case "bracketed_domain":
                properties[.domain] = "[" + host + "]"
                cookie = HTTPCookie(properties: properties)
            case "origin":
                properties[.originURL] = request
                cookie = HTTPCookie(properties: properties)
            default:
                cookie = HTTPCookie.cookies(withResponseHeaderFields: [
                    "Set-Cookie": name + "=1; Path=/"
                ], for: request).first { $0.name == name }
            }
            let key = hostLabel + "_" + form
            guard let cookie else {
                r.record(key + "_created", false)
                continue
            }
            r.record(key + "_domain", cookie.domain)

            for (label, document) in documents {
                storage.cookieAcceptPolicy = .always
                storage.setCookies([cookie], for: request, mainDocumentURL: document)
                let control = (storage.cookies ?? []).filter { $0.name == name }
                r.record(key + "_" + label + "_always", control.count)
                for entry in control { storage.deleteCookie(entry) }
                guard !control.isEmpty else { continue }

                storage.cookieAcceptPolicy = .onlyFromMainDocumentDomain
                storage.setCookies([cookie], for: request, mainDocumentURL: document)
                let stored = (storage.cookies ?? []).filter { $0.name == name }
                r.record(key + "_" + label + "_main_document", stored.count)
                for entry in stored { storage.deleteCookie(entry) }
            }
        }
    }
}
