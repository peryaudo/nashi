// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_header_name_case_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var a = URLRequest(url: u)
    var b = URLRequest(url: u)
    a.setValue("v", forHTTPHeaderField: "Accept")
    b.setValue("v", forHTTPHeaderField: "ACCEPT")
    r.record("equal", a == b)
}
