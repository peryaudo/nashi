// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_debug_description_1970(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 0.25)
    r.record("debugDescription", date.debugDescription)
    r.record("sameAsDescription", date.debugDescription == date.description)
    r.record("sameAsReflecting", String(reflecting: date) == date.debugDescription)
}
