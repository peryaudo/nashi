// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_text_forms(_ r: Recorder) {
    for (label, zone) in [("paris", TimeZone(identifier: "Europe/Paris")!), ("jst", TimeZone(identifier: "JST")!), ("negative", TimeZone(identifier: "GMT-7")!), ("odd", TimeZone(secondsFromGMT: -90)!), ("large", TimeZone(secondsFromGMT: 50400)!)] {
        r.record("\(label).description", zone.description)
        r.record("\(label).debugDescription", zone.debugDescription)
        r.record("\(label).reflecting", String(reflecting: zone))
    }
}
