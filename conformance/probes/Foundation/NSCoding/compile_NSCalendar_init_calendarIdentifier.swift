// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCalendar.init(calendarIdentifier:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCalendar_init_calendarIdentifier(_ r: Recorder) {
    let f: (NSCalendar.Identifier) -> NSCalendar? = NSCalendar.init(calendarIdentifier:)
    _ = f
    r.record("compiled", true)
}
