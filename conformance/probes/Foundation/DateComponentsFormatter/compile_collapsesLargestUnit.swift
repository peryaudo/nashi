// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_collapsesLargestUnit(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, Bool> = \DateComponentsFormatter.collapsesLargestUnit
    _ = path
    r.record("compiled", true)
}
