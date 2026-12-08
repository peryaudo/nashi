// SPDX-License-Identifier: Apache-2.0
// U38: Key("abc") and Key(rawValue: "abc") have equal hash values (compared, not recorded).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u38_init_vs_rawvalue_hash(_ r: Recorder) {
    r.record("same", NSAttributedString.Key("abc").hashValue == NSAttributedString.Key(rawValue: "abc").hashValue)
}
