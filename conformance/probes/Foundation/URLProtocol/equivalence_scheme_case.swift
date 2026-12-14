// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_scheme_case(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "HTTP://example.invalid/a")!)
    let second = URLRequest(url: URL(string: "http://example.invalid/a")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
