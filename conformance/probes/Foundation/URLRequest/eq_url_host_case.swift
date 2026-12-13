// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_url_host_case(_ r: Recorder) {
    var a = URLRequest(url: URL(string: "https://EXAMPLE.com/a")!)
    var b = URLRequest(url: URL(string: "https://example.com/a")!)
    r.record("equal", a == b)
    a.url = nil
    b.url = nil
    r.record("nil_equal", a == b)
}
