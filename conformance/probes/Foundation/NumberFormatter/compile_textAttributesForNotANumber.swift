// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_textAttributesForNotANumber(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, [String : Any]?> = \NumberFormatter.textAttributesForNotANumber
    _ = path
    r.record("compiled", true)
}
