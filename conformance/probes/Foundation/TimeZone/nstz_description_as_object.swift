// SPDX-License-Identifier: Apache-2.0
// U24 through the string conversions.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_description_as_object(_ r: Recorder) {
    let zone = NSTimeZone(name: "Asia/Tokyo")!
    r.record("describing", String(describing: zone))
    r.record("reflecting", String(reflecting: zone))
    r.record("interpolated", "\(zone)")
}
