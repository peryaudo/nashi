// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_description_struct_relative_url(_ r: Recorder) {
    let base = URL(string: "https://example.com/d/")!
    let q = URLRequest(url: URL(string: "x/y", relativeTo: base)!)
    r.record("description", q.description)
}
