// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_data_and_copy(_ r: Recorder) {
    let zone = NSTimeZone(name: "Europe/Paris")!
    r.record("empty", zone.data.isEmpty)
    r.record("tzif", zone.data.prefix(4).elementsEqual("TZif".utf8))
    r.record("offsetCount", NSTimeZone(forSecondsFromGMT: -7200).data.count)
    let copy = zone.copy() as! NSTimeZone
    r.record("name", copy.name)
    r.record("identical", copy === zone)
}
