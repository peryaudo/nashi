// SPDX-License-Identifier: Apache-2.0
// K1: == of two keys made by init(_:) from "a".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_k1_equal_same_raw(_ r: Recorder) {
    r.record("equal", NSAttributedString.Key("a") == NSAttributedString.Key("a"))
}
