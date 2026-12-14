// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_malformed(_ r: Recorder) {

    let inputs: [(String, [String: String], String)] = [
        ("input0", ["Set-Cookie": ""], "https://www.example.com/dir/page"),
        ("input1", ["Set-Cookie": "=1"], "https://www.example.com/dir/page"),
        ("input2", ["Set-Cookie": "a"], "https://www.example.com/dir/page"),
        ("input3", ["Set-Cookie": "a="], "https://www.example.com/dir/page"),
        ("input4", ["Set-Cookie": ";"], "https://www.example.com/dir/page"),
        ("input5", ["Set-Cookie": " a = 1 "], "https://www.example.com/dir/page")
    ]
    for (label, headers, address) in inputs {
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: headers, for: URL(string: address)!)
        r.record(label + "_count", cookies.count)
        r.record(label + "_names", cookies.map { $0.name })
        r.record(label + "_values", cookies.map { $0.value })
    }
}
