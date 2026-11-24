// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_init_identifier_basic(_ r: Recorder) {
    let cal = Calendar(identifier: .gregorian)
    r.record("isGregorian", cal.identifier == .gregorian)
}
