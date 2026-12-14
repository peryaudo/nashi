// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_relative(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "a", relativeTo: URL(string: "https://example.invalid/base/")!)!)
    let second = URLRequest(url: URL(string: "https://example.invalid/base/a")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
