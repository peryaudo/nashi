// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_defaultFormatterBehavior(_ r: Recorder) {
    let get: () -> NumberFormatter.Behavior = NumberFormatter.defaultFormatterBehavior
    _ = get
    r.record("compiled", true)
}
