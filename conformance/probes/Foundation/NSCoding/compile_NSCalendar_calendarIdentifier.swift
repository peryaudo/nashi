// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCalendar.calendarIdentifier: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCalendar_calendarIdentifier(_ r: Recorder) {
    let path: KeyPath<NSCalendar, NSCalendar.Identifier> = \NSCalendar.calendarIdentifier
    _ = path
    r.record("compiled", true)
}
