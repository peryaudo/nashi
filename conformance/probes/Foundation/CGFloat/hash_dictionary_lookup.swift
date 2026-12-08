// SPDX-License-Identifier: Apache-2.0
// Dictionary keys of CGFloat found by equal values built otherwise.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_dictionary_lookup(_ r: Recorder) {
    let d: [CGFloat: String] = [1: "one", 0.5: "half"]
    r.record("literal", d[1.0])
    r.record("fromInt", d[CGFloat(Int(1))])
    r.record("sum", d[CGFloat(0.25) + CGFloat(0.25)])
    r.record("missing", d[2])
}
