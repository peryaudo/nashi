// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_matches_reference(_ r: Recorder) {
    r.record("equal", Date(timeIntervalSince1970: 978307205) == Date(timeIntervalSinceReferenceDate: 5))
    r.record("equalBefore2001", Date(timeIntervalSince1970: 978307100) == Date(timeIntervalSinceReferenceDate: -100))
}
