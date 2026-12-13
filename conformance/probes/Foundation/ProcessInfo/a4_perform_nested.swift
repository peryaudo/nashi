// SPDX-License-Identifier: Apache-2.0
// A4: a performActivity inside the block of another runs both blocks, in order.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a4_perform_nested(_ r: Recorder) {
    var order: [String] = []
    ProcessInfo.processInfo.performActivity(options: .userInitiated, reason: "first") {
        order.append("first_begin")
        ProcessInfo.processInfo.performActivity(options: .background, reason: "second") { order.append("second") }
        order.append("first_end")
    }
    order.append("returned")
    r.record("order", order)
}
