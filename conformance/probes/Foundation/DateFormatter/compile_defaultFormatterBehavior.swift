// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_defaultFormatterBehavior(_ r: Recorder) {
    let get: () -> DateFormatter.Behavior = { DateFormatter.defaultFormatterBehavior }
    let set: (DateFormatter.Behavior) -> Void = { DateFormatter.defaultFormatterBehavior = $0 }
    _ = (get, set)
    r.record("compiled", true)
}
