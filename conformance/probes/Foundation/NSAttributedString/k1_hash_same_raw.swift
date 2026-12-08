// SPDX-License-Identifier: Apache-2.0
// K1: two keys made by init(_:) from "abc" have equal hash values (compared, not recorded).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_k1_hash_same_raw(_ r: Recorder) {
    r.record("same", NSAttributedString.Key("abc").hashValue == NSAttributedString.Key("abc").hashValue)
}
