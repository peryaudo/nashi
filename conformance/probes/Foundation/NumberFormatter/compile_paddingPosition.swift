// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_paddingPosition(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, NumberFormatter.PadPosition> = \NumberFormatter.paddingPosition
    _ = path
    r.record("compiled", true)
}
