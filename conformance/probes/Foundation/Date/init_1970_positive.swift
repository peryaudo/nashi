// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_positive(_ r: Recorder) {
    r.record("referenceDate", Date(timeIntervalSince1970: 978307200).timeIntervalSinceReferenceDate)
    r.record("billion", Date(timeIntervalSince1970: 1e9).timeIntervalSinceReferenceDate)
}
