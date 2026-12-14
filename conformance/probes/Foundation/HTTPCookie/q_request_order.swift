// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_q_request_order(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    r.record("empty", HTTPCookie.requestHeaderFields(with: []))
    guard let a = make("a"), let b = make("b", "2") else {
        r.record("created", false)
        return
    }
    r.record("single", HTTPCookie.requestHeaderFields(with: [a]))
    r.record("forward", HTTPCookie.requestHeaderFields(with: [a, b]))
    r.record("reverse", HTTPCookie.requestHeaderFields(with: [b, a]))
}
