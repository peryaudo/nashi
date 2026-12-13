// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCalendar.Identifier: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_type_NSCalendar_Identifier(_ r: Recorder) {
    let type: Any.Type = NSCalendar.Identifier.self
    _ = type
    r.record("compiled", true)
}
