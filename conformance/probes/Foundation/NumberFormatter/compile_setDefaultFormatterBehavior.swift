// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_setDefaultFormatterBehavior(_ r: Recorder) {
    let set: (NumberFormatter.Behavior) -> Void = NumberFormatter.setDefaultFormatterBehavior(_:)
    _ = set
    r.record("compiled", true)
}
