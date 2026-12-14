// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_main_document_site_boundaries(_ r: Recorder) {
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    defer { storage.cookieAcceptPolicy = originalPolicy }

    let cases = [
        ("public_suffix_same_site", "a.example.co.uk", "b.example.co.uk"),
        ("public_suffix_other_site", "a.example.co.uk", "b.other.co.uk"),
        ("private_suffix_same_site", "a.example.github.io", "b.example.github.io"),
        ("private_suffix_other_site", "example.github.io", "other.github.io"),
        ("ipv4_same_host", "192.0.2.1", "192.0.2.1"),
        ("ipv4_shared_suffix", "192.0.2.1", "198.51.2.1"),
        ("ipv6_same_host", "[2001:db8::1]", "[2001:db8::1]"),
        ("ipv6_other_host", "[2001:db8::1]", "[2001:db8::2]"),
        ("single_label_same_host", "intranet", "intranet"),
        ("single_label_other_host", "intranet", "otherintranet")
    ]
    for (label, requestHost, documentHost) in cases {
        let name = "nashi_s_main_document_site_boundaries_" + label
        guard let cookie = HTTPCookie(properties: [
            .name: name, .value: "1", .domain: requestHost, .path: "/"
        ]) else {
            r.record(label + "_created", false)
            continue
        }
        let request = URL(string: "https://" + requestHost + "/")!
        let document = URL(string: "https://" + documentHost + "/")!

        storage.cookieAcceptPolicy = .always
        storage.setCookies([cookie], for: request, mainDocumentURL: document)
        let control = (storage.cookies ?? []).filter { $0.name == name }
        r.record(label + "_always", control.count)
        for entry in control { storage.deleteCookie(entry) }

        storage.cookieAcceptPolicy = .onlyFromMainDocumentDomain
        storage.setCookies([cookie], for: request, mainDocumentURL: document)
        let stored = (storage.cookies ?? []).filter { $0.name == name }
        r.record(label, stored.count)
        for entry in stored { storage.deleteCookie(entry) }
    }
}
