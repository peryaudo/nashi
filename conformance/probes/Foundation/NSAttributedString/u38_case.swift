// SPDX-License-Identifier: Apache-2.0
// U38: == of Key("a") and Key("A").
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u38_case(_ r: Recorder) {
    r.record("equal", NSAttributedString.Key("a") == NSAttributedString.Key("A"))
}
