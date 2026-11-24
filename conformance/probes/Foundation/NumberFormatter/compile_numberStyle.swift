// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_numberStyle(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, NumberFormatter.Style> = \NumberFormatter.numberStyle
    _ = path
    r.record("compiled", true)
}
