// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultFormatterBehavior_set_to_own_value(_ r: Recorder) {
    let before = DateFormatter.defaultFormatterBehavior
    DateFormatter.defaultFormatterBehavior = before
    r.record("unchanged", DateFormatter.defaultFormatterBehavior == before)
}
