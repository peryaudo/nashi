// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_includesTimeRemainingPhrase(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, Bool> = \DateComponentsFormatter.includesTimeRemainingPhrase
    _ = path
    r.record("compiled", true)
}
