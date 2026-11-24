// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_setDefaultFormatterBehavior_existing_instance(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    let f = NumberFormatter()
    let instanceBefore = f.formatterBehavior
    NumberFormatter.setDefaultFormatterBehavior(.default)
    r.record("instanceUnchanged", f.formatterBehavior == instanceBefore)
    NumberFormatter.setDefaultFormatterBehavior(before)
}
