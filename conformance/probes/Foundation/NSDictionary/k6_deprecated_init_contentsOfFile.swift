// SPDX-License-Identifier: Apache-2.0
// K6: whether a member deprecated in iOS 27.3 builds against the oracle's SDK (compiled, never run).
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_k6_deprecated_init_contentsOfFile(_ r: Recorder) {
    let f: (String) -> NSDictionary? = { NSDictionary(contentsOfFile: $0) }
    _ = f
    r.record("compiled", true)
}
