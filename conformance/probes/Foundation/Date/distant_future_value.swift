// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_future_value(_ r: Recorder) {
    r.record("sinceReference", Date.distantFuture.timeIntervalSinceReferenceDate)
}
