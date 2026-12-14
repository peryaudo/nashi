// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_method_alternate(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "https://other.invalid/b")!)
    var second = URLRequest(url: URL(string: "https://other.invalid/b")!)
    second.httpMethod = "DELETE"
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
