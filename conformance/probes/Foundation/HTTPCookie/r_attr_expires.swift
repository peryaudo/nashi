// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_attr_expires(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("input0", ["Set-Cookie": "a=1; Expires=Wed, 21 Oct 2037 07:28:00 GMT"], "https://www.example.com/dir/page"),
        ("input1", ["Set-Cookie": "a=1; expires=invalid"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_expiry", cookies.map { $0.expiresDate.map { $0.timeIntervalSince1970 as Any } ?? NSNull() })
    }
}
