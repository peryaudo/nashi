// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_body_set_struct_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.httpBody = Data("hello".utf8)
    r.record("body", q.httpBody.map { [UInt8]($0) })
}
