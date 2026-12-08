// SPDX-License-Identifier: Apache-2.0
// U38: == of Key("abc") and Key("abd").
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u38_different_not_equal(_ r: Recorder) {
    r.record("equal", NSAttributedString.Key("abc") == NSAttributedString.Key("abd"))
}
