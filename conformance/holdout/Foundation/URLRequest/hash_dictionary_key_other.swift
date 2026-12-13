// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_hash_dictionary_key_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var a = URLRequest(url: u)
    a.httpMethod = "PUT"
    let d: [URLRequest: Int] = [a: 1]
    var b = URLRequest(url: u)
    r.record("missing", d[b])
    b.httpMethod = "PUT"
    r.record("found", d[b])
}
