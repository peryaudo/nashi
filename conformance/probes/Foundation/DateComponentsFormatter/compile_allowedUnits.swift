// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_allowedUnits(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, NSCalendar.Unit> = \DateComponentsFormatter.allowedUnits
    _ = path
    r.record("compiled", true)
}
