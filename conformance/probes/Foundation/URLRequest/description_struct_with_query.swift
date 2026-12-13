// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_description_struct_with_query(_ r: Recorder) {
    let q = URLRequest(url: URL(string: "https://example.com/p?a=1#f")!)
    r.record("description", q.description)
}
