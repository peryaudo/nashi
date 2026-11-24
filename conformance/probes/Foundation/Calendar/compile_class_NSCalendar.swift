// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_class_NSCalendar(_ r: Recorder) {
    let type: NSCalendar.Type = NSCalendar.self
    _ = type
    let parent: NSObject.Type = NSCalendar.self
    _ = parent
    r.record("referenceTypeIsNSCalendar", Calendar.ReferenceType.self == NSCalendar.self)
}
