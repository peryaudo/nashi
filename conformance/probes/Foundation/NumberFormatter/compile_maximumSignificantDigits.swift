// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_maximumSignificantDigits(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Int> = \NumberFormatter.maximumSignificantDigits
    _ = path
    r.record("compiled", true)
}
