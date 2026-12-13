// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCalendar: NSSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCalendar_conforms_nssecurecoding(_ r: Recorder) {
    let value: any NSSecureCoding.Type = NSCalendar.self
    _ = value
    r.record("compiled", true)
}
