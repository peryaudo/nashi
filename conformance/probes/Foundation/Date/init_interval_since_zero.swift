// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_zero(_ r: Recorder) {
    let base = Date(timeIntervalSinceReferenceDate: 12345.678)
    r.record("equalsBase", Date(timeInterval: 0, since: base) == base)
    r.record("negativeZeroEqualsBase", Date(timeInterval: -0.0, since: base) == base)
}
