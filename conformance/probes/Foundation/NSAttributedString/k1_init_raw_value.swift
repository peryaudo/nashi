// SPDX-License-Identifier: Apache-2.0
// K1: rawValue of NSAttributedString.Key("abc").
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_k1_init_raw_value(_ r: Recorder) {
    r.record("raw", NSAttributedString.Key("abc").rawValue)
}
