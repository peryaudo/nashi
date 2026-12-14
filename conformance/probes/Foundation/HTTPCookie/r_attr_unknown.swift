// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_attr_unknown(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("input0", ["Set-Cookie": "a=1; Foo=bar"], "https://www.example.com/dir/page"),
        ("input1", ["Set-Cookie": "a=1; foo=bar"], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_kept", cookies.map { $0.properties?[HTTPCookiePropertyKey("Foo")] != nil })
    }
}
