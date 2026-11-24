// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_debug_description_basic(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0)
    r.record("debugDescription", date.debugDescription)
    r.record("sameAsDescription", date.debugDescription == date.description)
}
