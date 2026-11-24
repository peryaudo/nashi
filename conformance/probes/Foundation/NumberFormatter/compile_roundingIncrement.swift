// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_roundingIncrement(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, NSNumber?> = \NumberFormatter.roundingIncrement
    _ = path
    r.record("compiled", true)
}
