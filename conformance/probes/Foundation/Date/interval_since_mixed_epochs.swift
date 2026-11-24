// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_mixed_epochs(_ r: Recorder) {
    let epoch = Date(timeIntervalSince1970: 0)
    let reference = Date(timeIntervalSinceReferenceDate: 0)
    r.record("referenceSinceEpoch", reference.timeIntervalSince(epoch))
    r.record("epochSinceReference", epoch.timeIntervalSince(reference))
}
