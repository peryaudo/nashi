// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_multiplier(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, NSNumber?> = \NumberFormatter.multiplier
    _ = path
    r.record("compiled", true)
}
