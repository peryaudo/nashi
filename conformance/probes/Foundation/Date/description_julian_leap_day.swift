// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_julian_leap_day(_ r: Recorder) {
    // 28 and 29 February and 1 March 1500 in the Julian calendar.
    let instants: [Double] = [-15804288000, -15804201600, -15804115200]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description })
}
