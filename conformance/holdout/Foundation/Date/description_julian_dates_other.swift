// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_julian_dates_other(_ r: Recorder) {
    // The Julian 29 February and 1 March 1000, and 28 and 29 February and 1 March of year 4.
    let instants: [Double] = [-31583001600, -31582915200, -63014457600, -63014371200, -63014284800]
    r.record("descriptions", instants.map { Date(timeIntervalSinceReferenceDate: $0).description })
}
