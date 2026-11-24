// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_textAttributesForNegativeValues(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, [String : Any]?> = \NumberFormatter.textAttributesForNegativeValues
    _ = path
    r.record("compiled", true)
}
