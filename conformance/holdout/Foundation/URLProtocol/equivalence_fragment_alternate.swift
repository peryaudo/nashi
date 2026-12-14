// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_fragment_alternate(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "https://other.invalid/b")!)
    let second = URLRequest(url: URL(string: "https://other.invalid/b#tail")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
