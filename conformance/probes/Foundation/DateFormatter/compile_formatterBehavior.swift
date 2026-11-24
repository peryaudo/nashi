// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_formatterBehavior(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, DateFormatter.Behavior> = \DateFormatter.formatterBehavior
    _ = path
    r.record("compiled", true)
}
