// SPDX-License-Identifier: Apache-2.0
// A4: performActivity with .userInitiated runs the block once.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a4_perform_user_initiated(_ r: Recorder) {
    var count = 0
    ProcessInfo.processInfo.performActivity(options: .userInitiated, reason: "probe") { count += 1 }
    r.record("count", count)
}
