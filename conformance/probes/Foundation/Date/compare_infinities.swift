// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compare_infinities(_ r: Recorder) {
    let low = Date(timeIntervalSinceReferenceDate: -.infinity)
    let high = Date(timeIntervalSinceReferenceDate: .infinity)
    r.record("lowToHigh", low.compare(high).rawValue)
    r.record("highToLow", high.compare(low).rawValue)
    r.record("highToHigh", high.compare(high).rawValue)
}
