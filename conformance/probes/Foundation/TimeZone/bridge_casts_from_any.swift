// SPDX-License-Identifier: Apache-2.0
// U34.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_bridge_casts_from_any(_ r: Recorder) {
    let value: Any = TimeZone(identifier: "Asia/Tokyo")!
    let object: Any = NSTimeZone(name: "Europe/London")!
    r.record("valueAsClass", (value as? NSTimeZone)?.name)
    r.record("valueAsValue", (value as? TimeZone)?.identifier)
    r.record("objectAsClass", (object as? NSTimeZone)?.name)
    r.record("objectAsValue", (object as? TimeZone)?.identifier)
    r.record("stringAsValue", (("Asia/Tokyo" as Any) as? TimeZone)?.identifier)
}
