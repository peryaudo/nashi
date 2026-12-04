// SPDX-License-Identifier: Apache-2.0
// K6: whether a member deprecated in iOS 27.3 builds against the oracle's SDK (compiled, never run).
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_k6_deprecated_init_contentsOfURL(_ r: Recorder) {
    let f: (URL) -> NSDictionary? = { NSDictionary(contentsOfURL: $0) }
    _ = f
    r.record("compiled", true)
}
