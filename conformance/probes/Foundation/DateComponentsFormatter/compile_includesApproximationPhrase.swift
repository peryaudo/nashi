// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_includesApproximationPhrase(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, Bool> = \DateComponentsFormatter.includesApproximationPhrase
    _ = path
    r.record("compiled", true)
}
