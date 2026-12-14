// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_main_document_wildcard_kawasaki(_ r: Recorder) {
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    defer { storage.cookieAcceptPolicy = originalPolicy }

    let cases = [
        ("same_site", "a.one.test.kawasaki.jp", "b.one.test.kawasaki.jp"),
        ("other_site", "a.one.test.kawasaki.jp", "b.two.test.kawasaki.jp")
    ]
    for (label, requestHost, documentHost) in cases {
        let name = "nashi_s_main_document_wildcard_kawasaki_" + label
        let request = URL(string: "https://" + requestHost + "/")!
        let document = URL(string: "https://" + documentHost + "/")!
        guard let cookie = HTTPCookie(properties: [
            .name: name, .value: "1", .domain: requestHost, .path: "/"
        ]) else {
            r.record(label + "_created", false)
            continue
        }

        for (policyLabel, policy) in [
            ("always", HTTPCookie.AcceptPolicy.always),
            ("main_document", .onlyFromMainDocumentDomain)
        ] {
            storage.cookieAcceptPolicy = policy
            storage.setCookies([cookie], for: request, mainDocumentURL: document)
            let stored = (storage.cookies ?? []).filter { $0.name == name }
            r.record(label + "_" + policyLabel, stored.count)
            for entry in stored { storage.deleteCookie(entry) }
        }
    }
}
