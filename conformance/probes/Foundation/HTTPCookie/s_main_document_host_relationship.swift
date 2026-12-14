// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_main_document_host_relationship(_ r: Recorder) {
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    storage.cookieAcceptPolicy = .onlyFromMainDocumentDomain
    defer { storage.cookieAcceptPolicy = originalPolicy }

    let cases = [
        ("same_subdomain", "www.example.com", "www.example.com"),
        ("parent_document", "www.example.com", "example.com"),
        ("sibling_document", "a.example.com", "b.example.com"),
        ("request_suffix_only", "notexample.com", "example.com"),
        ("document_suffix_only", "example.com", "notexample.com")
    ]
    for (label, requestHost, documentHost) in cases {
        let name = "nashi_s_main_document_host_relationship_" + label
        guard let cookie = HTTPCookie(properties: [
            .name: name, .value: "1", .domain: requestHost, .path: "/"
        ]) else {
            r.record(label + "_created", false)
            continue
        }
        let request = URL(string: "https://" + requestHost + "/")!
        let document = URL(string: "https://" + documentHost + "/")!
        storage.setCookies([cookie], for: request, mainDocumentURL: document)
        let stored = (storage.cookies ?? []).filter { $0.name == name }
        r.record(label, stored.count)
        for entry in stored { storage.deleteCookie(entry) }
    }
}
