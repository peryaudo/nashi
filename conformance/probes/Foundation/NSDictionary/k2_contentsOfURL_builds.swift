// SPDX-License-Identifier: Apache-2.0
// K2: whether NSDictionary(contentsOfURL:) builds (compiled, never run).
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_k2_contentsOfURL_builds(_ r: Recorder) {
    let f: (URL) -> NSDictionary? = { NSDictionary(contentsOfURL: $0) }
    _ = f
    r.record("compiled", true)
}
