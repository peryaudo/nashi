// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_identical(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "https://example.invalid/a")!)
    let second = URLRequest(url: URL(string: "https://example.invalid/a")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
