// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_defaults(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("plain", ["Set-Cookie": "a=1"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_names", cookies.map { $0.name })
        r.record(label + "_values", cookies.map { $0.value })
        r.record(label + "_domains", cookies.map { $0.domain })
        r.record(label + "_paths", cookies.map { $0.path })
        r.record(label + "_versions", cookies.map { $0.version })
        r.record(label + "_sessions", cookies.map { $0.isSessionOnly })
        r.record(label + "_expiry", cookies.map { $0.expiresDate.map { $0.timeIntervalSince1970 as Any } ?? NSNull() })
    }
}
