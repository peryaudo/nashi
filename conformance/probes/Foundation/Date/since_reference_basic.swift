// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_reference_basic(_ r: Recorder) {
    r.record("fromReference", Date(timeIntervalSinceReferenceDate: 1234.5).timeIntervalSinceReferenceDate)
    r.record("from1970", Date(timeIntervalSince1970: 1234.5).timeIntervalSinceReferenceDate)
}
