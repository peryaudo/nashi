// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_attr_other_path(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("other", ["Set-Cookie": "id=two; pAtH=/assets"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_path", cookies.map { $0.path })
    }
}
