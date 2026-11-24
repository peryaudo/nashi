// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_isPartialStringValidationEnabled(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Bool> = \NumberFormatter.isPartialStringValidationEnabled
    _ = path
    r.record("compiled", true)
}
