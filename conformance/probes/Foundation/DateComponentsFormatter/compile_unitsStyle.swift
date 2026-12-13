// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_unitsStyle(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, DateComponentsFormatter.UnitsStyle> = \DateComponentsFormatter.unitsStyle
    _ = path
    r.record("compiled", true)
}
