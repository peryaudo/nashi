// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_description_struct_other(_ r: Recorder) {
    let q = URLRequest(url: URL(string: "http://example.org:8080/z")!)
    r.record("description", q.description)
    r.record("debug", q.debugDescription)
}
