// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_generatesDecimalNumbers(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Bool> = \NumberFormatter.generatesDecimalNumbers
    _ = path
    r.record("compiled", true)
}
