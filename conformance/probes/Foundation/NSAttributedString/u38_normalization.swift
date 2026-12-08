// SPDX-License-Identifier: Apache-2.0
// U38: == of Key("\u{00E9}") and Key("e\u{0301}"), which are equal as Swift strings.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u38_normalization(_ r: Recorder) {
    r.record("equal", NSAttributedString.Key("\u{00E9}") == NSAttributedString.Key("e\u{0301}"))
}
