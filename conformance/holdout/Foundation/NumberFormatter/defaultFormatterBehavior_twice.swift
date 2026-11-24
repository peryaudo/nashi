// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_defaultFormatterBehavior_twice(_ r: Recorder) {
    r.record("same", NumberFormatter.defaultFormatterBehavior() == NumberFormatter.defaultFormatterBehavior())
    r.record("isDefaultCase", NumberFormatter.defaultFormatterBehavior() == .default)
}
