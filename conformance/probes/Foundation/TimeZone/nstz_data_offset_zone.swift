// SPDX-License-Identifier: Apache-2.0
// U26: a zone made from an offset.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_data_offset_zone(_ r: Recorder) {
    let zone = NSTimeZone(forSecondsFromGMT: 3600)
    r.record("count", zone.data.count)
}
