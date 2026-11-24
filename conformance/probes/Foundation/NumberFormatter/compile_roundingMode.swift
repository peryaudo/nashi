// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_roundingMode(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, NumberFormatter.RoundingMode> = \NumberFormatter.roundingMode
    _ = path
    r.record("compiled", true)
}
