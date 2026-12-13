// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCalendar.Identifier.gregorian: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCalendar_Identifier_gregorian(_ r: Recorder) {
    let value: NSCalendar.Identifier = NSCalendar.Identifier.gregorian
    _ = value
    r.record("compiled", true)
}
