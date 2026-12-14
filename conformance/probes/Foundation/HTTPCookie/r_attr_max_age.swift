// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_attr_max_age(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("input0", ["Set-Cookie": "a=1; Max-Age=60"], "https://www.example.com/dir/page"),
        ("input1", ["Set-Cookie": "a=1; Max-Age=0"], "https://www.example.com/dir/page"),
        ("input2", ["Set-Cookie": "a=1; max-age=3600"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_has_expiry", cookies.map { $0.expiresDate != nil })
        r.record(label + "_future", cookies.map { $0.expiresDate.map { $0.timeIntervalSinceNow > 10 } ?? false })
    }
}
