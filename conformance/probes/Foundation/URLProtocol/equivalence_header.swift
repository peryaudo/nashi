// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_header(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "https://example.invalid/a")!)
    var second = URLRequest(url: URL(string: "https://example.invalid/a")!)
    second.setValue("b", forHTTPHeaderField: "X-Probe")
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
