// SPDX-License-Identifier: Apache-2.0
// U26: the zone file's header. Its length is the host's data and is not recorded.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_data_header(_ r: Recorder) {
    let zone = NSTimeZone(name: "Asia/Tokyo")!
    r.record("empty", zone.data.isEmpty)
    r.record("tzif", zone.data.prefix(4).elementsEqual("TZif".utf8))
}
