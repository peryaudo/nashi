// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_p_properties_full(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("cookie", [.version: "1", .originURL: URL(string: "https://example.com/a")!,
            .expires: Date(timeIntervalSince1970: 2_139_682_080), .maximumAge: "3600",
            .discard: "FALSE", .secure: "TRUE", .comment: "c",
            .commentURL: "https://example.com/c", .port: "443",
            .sameSitePolicy: "lax", .setByJavaScript: "TRUE"])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record("created", cookie != nil)
        guard let cookie, let properties = cookie.properties else {
            r.record("types", nil)
            return
        }
        func kind(_ value: Any) -> String {
            if value is String { return "String" }
            if value is Date { return "Date" }
            if value is URL { return "URL" }
            if value is [NSNumber] { return "[NSNumber]" }
            if value is NSNumber { return "NSNumber" }
            return String(describing: type(of: value))
        }
        r.record(label, Dictionary(uniqueKeysWithValues: properties.map { ($0.key.rawValue, kind($0.value)) }))
        r.record("port_elements", (properties[.port] as? [NSNumber])?.map { $0.intValue })
        let canReplay = properties[.commentURL].map { $0 is String } ?? true
        r.record("can_replay_comment_url", canReplay)
        guard canReplay else { return }

        let copy = HTTPCookie(properties: properties)
        r.record("round_trip", copy != nil)
        if let copy {
            r.record("matching_fields", [
                "name": cookie.name == copy.name, "value": cookie.value == copy.value,
                "domain": cookie.domain == copy.domain, "path": cookie.path == copy.path,
                "version": cookie.version == copy.version, "secure": cookie.isSecure == copy.isSecure,
                "http_only": cookie.isHTTPOnly == copy.isHTTPOnly, "session": cookie.isSessionOnly == copy.isSessionOnly,
                "has_expiry": (cookie.expiresDate != nil) == (copy.expiresDate != nil),
                "ports": cookie.portList == copy.portList,
                "comment": cookie.comment == copy.comment, "comment_url": cookie.commentURL == copy.commentURL,
                "same_site": cookie.sameSitePolicy == copy.sameSitePolicy
            ])
        }
    }
}
