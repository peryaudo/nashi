// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultFormatterBehavior_value(_ r: Recorder) {
    let value = DateFormatter.defaultFormatterBehavior
    r.record("rawValue", value.rawValue)
    r.record("isDefaultCase", value == .default)
    r.record("is10_4", value == .behavior10_4)
}
