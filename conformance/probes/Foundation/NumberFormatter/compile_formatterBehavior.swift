// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_formatterBehavior(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, NumberFormatter.Behavior> = \NumberFormatter.formatterBehavior
    _ = path
    r.record("compiled", true)
}
