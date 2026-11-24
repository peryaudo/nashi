// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_reference_fraction(_ r: Recorder) {
    let tenth = Date(timeIntervalSinceReferenceDate: 0.1)
    let nano = Date(timeIntervalSinceReferenceDate: 1e-9)
    r.record("tenthKept", tenth.timeIntervalSinceReferenceDate == 0.1)
    r.record("nanoKept", nano.timeIntervalSinceReferenceDate == 1e-9)
    r.record("since1970", Date(timeIntervalSinceReferenceDate: 3600.75).timeIntervalSince1970)
}
