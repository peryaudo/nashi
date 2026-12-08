// SPDX-License-Identifier: Apache-2.0
// K1: a Set of keys from "a", "b", "a": its count.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_k1_set_of_keys(_ r: Recorder) {
    let s: Set<NSAttributedString.Key> = [NSAttributedString.Key("a"), NSAttributedString.Key("b"), NSAttributedString.Key("a")]
    r.record("count", s.count)
}
