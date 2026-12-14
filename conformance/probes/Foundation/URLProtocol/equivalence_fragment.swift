// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_fragment(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "https://example.invalid/a#one")!)
    let second = URLRequest(url: URL(string: "https://example.invalid/a#two")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
