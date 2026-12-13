// SPDX-License-Identifier: Apache-2.0
// Holdout: nested performActivity runs both blocks once.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_perform_nested(_ r: Recorder) {
    var order: [String] = []
    ProcessInfo.processInfo.performActivity(options: .latencyCritical, reason: "outer") {
        order.append("outer")
        ProcessInfo.processInfo.performActivity(options: [], reason: "inner") { order.append("inner") }
    }
    r.record("order", order)
}
