// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compare_nan(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    let date = Date(timeIntervalSinceReferenceDate: 0)
    r.record("nanToNumber", undefined.compare(date).rawValue)
    r.record("numberToNaN", date.compare(undefined).rawValue)
    r.record("nanToNaN", undefined.compare(undefined).rawValue)
}
