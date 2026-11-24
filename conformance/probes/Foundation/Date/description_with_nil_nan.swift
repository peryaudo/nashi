// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_nil_nan(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: .nan)
    r.record("description", date.description(with: nil))
    r.record("sameAsDescription", date.description(with: nil) == date.description)
}
