// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_1970_basic(_ r: Recorder) {
    r.record("referenceDate", Date(timeIntervalSinceReferenceDate: 0).timeIntervalSince1970)
    r.record("later", Date(timeIntervalSinceReferenceDate: 3600).timeIntervalSince1970)
}
