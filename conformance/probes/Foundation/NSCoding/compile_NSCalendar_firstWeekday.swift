// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCalendar.firstWeekday: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCalendar_firstWeekday(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSCalendar, Int> = \NSCalendar.firstWeekday
    _ = path
    r.record("compiled", true)
}
