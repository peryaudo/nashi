// SPDX-License-Identifier: Apache-2.0
// A4: performActivity with an empty reason runs the block once.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a4_perform_empty_reason(_ r: Recorder) {
    var count = 0
    ProcessInfo.processInfo.performActivity(options: .background, reason: "") { count += 1 }
    r.record("count", count)
}
