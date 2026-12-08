// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_objects_equal(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 1_000_000_000.25)
    let a = date as NSDate
    let b = date as NSDate
    r.record("isEqual", a.isEqual(b))
    r.record("hashEqual", a.hash == b.hash)
    r.record("inArray", [a].contains(b))
    r.record("differentIsEqual", a.isEqual(Date(timeIntervalSince1970: 1_000_000_001) as NSDate))
}
