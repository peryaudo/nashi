// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_referenceDate(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, Date?> = \DateComponentsFormatter.referenceDate
    _ = path
    r.record("compiled", true)
}
