// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_advanced_negative(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 100)
    r.record("sinceReference", date.advanced(by: -160.5).timeIntervalSinceReferenceDate)
}
