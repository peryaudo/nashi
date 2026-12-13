// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_init_struct_keeps_query_and_fragment(_ r: Recorder) {
    let u = URL(string: "https://example.com/p?a=1&b=2#f")!
    let q = URLRequest(url: u)
    r.record("url", q.url?.absoluteString)
}
