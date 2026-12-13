// SPDX-License-Identifier: Apache-2.0
// U26: whether the zero offset zones carry data.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_data_zero_zones(_ r: Recorder) {
    for name in ["GMT", "UTC"] {
        let zone = NSTimeZone(name: name)!
        r.record("\(name).empty", zone.data.isEmpty)
        r.record("\(name).tzif", zone.data.prefix(4).elementsEqual("TZif".utf8))
    }
}
