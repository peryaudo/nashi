// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_defaultFormatterBehavior_matches_new_instance(_ r: Recorder) {
    let behavior = NumberFormatter.defaultFormatterBehavior()
    r.record("same", NumberFormatter().formatterBehavior == behavior)
}
