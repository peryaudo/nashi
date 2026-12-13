// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_description_struct_nil_url_other(_ r: Recorder) {
    var q = URLRequest(url: URL(string: "http://example.org/")!)
    q.url = nil
    r.record("description", q.description)
}
