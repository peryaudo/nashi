// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_q_request_special(_ r: Recorder) {
    func make(_ name: String, _ value: String = "1", domain: String = "example.com",
              path: String = "/", attributes: [HTTPCookiePropertyKey: Any] = [:]) -> HTTPCookie? {
        let required: [HTTPCookiePropertyKey: Any] = [.name: name, .value: value, .domain: domain, .path: path]
        return HTTPCookie(properties: required.merging(attributes) { _, replacement in replacement })
    }
    for (index, value) in ["", "x y", "x;y"].enumerated() {
        let cookie = make("a", value)
        r.record("input_" + String(index), cookie.map { HTTPCookie.requestHeaderFields(with: [$0]) })
    }
}
