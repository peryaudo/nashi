// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_description_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u)
    r.record("description", q.description)
    r.record("debug", q.debugDescription)
    r.record("same", q.description == q.debugDescription)
}
