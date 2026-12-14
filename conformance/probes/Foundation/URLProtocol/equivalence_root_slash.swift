// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_root_slash(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "http://example.invalid")!)
    let second = URLRequest(url: URL(string: "http://example.invalid/")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
