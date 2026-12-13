// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_class_text(_ r: Recorder) {
    for (label, zone) in [("paris", NSTimeZone(name: "Atlantic/Reykjavik")!), ("negative", NSTimeZone(forSecondsFromGMT: -34200))] {
        r.record("\(label).description", zone.description)
        r.record("\(label).debugDescription", zone.debugDescription)
    }
}
