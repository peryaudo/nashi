// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_julian_dates_other(_ r: Recorder) {
    // 1500-02-19 and the Julian 28 and 29 February and 1 March of year 0.
    let instants: [Double] = [-15805065600, -63140688000, -63140601600, -63140515200]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description })
}
