// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_old_and_out_of_range(_ r: Recorder) {
    r.record("year1000", Date(timeIntervalSinceReferenceDate: -31575484800).description)
    r.record("year1582", Date(timeIntervalSinceReferenceDate: -13198032000).description)
    r.record("farFuture", Date(timeIntervalSinceReferenceDate: 1e12).description)
    r.record("farPast", Date(timeIntervalSinceReferenceDate: -1e12).description)
}
