// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compare_distant_and_adjacent(_ r: Recorder) {
    let value = 700000000.0
    r.record("pastToFuture", Date.distantPast.compare(Date.distantFuture).rawValue)
    r.record("futureToPast", Date.distantFuture.compare(Date.distantPast).rawValue)
    r.record("valueToNextUp", Date(timeIntervalSinceReferenceDate: value).compare(Date(timeIntervalSinceReferenceDate: value.nextUp)).rawValue)
    r.record("copyToCopy", Date(timeIntervalSince1970: 3).compare(Date(timeIntervalSince1970: 3)).rawValue)
    r.record("infinityToNaN", Date(timeIntervalSinceReferenceDate: .infinity).compare(Date(timeIntervalSinceReferenceDate: .nan)).rawValue)
}
