// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultFormatterBehavior_matches_new_formatter(_ r: Recorder) {
    let f = DateFormatter()
    r.record("equal", f.formatterBehavior == DateFormatter.defaultFormatterBehavior)
}
