// SPDX-License-Identifier: Apache-2.0
// O21: name set to "probe.op" and to nil, queuePriority set to high and qualityOfService set to
// utility read back.
import Foundation
import ProbeKit

private func qosName(_ q: QualityOfService) -> String {
    switch q {
    case .userInteractive: return "userInteractive"
    case .userInitiated: return "userInitiated"
    case .utility: return "utility"
    case .background: return "background"
    case .default: return "default"
    @unknown default: return "unknown"
    }
}

private func priorityName(_ p: Operation.QueuePriority) -> String {
    switch p {
    case .veryLow: return "veryLow"
    case .low: return "low"
    case .normal: return "normal"
    case .high: return "high"
    case .veryHigh: return "veryHigh"
    @unknown default: return "unknown"
    }
}

func probe_Foundation_Threading_o21_properties_roundtrip(_ r: Recorder) {
    let op = Operation()
    op.name = "probe.op"
    let named = op.name
    op.name = nil
    r.record("name", named)
    r.record("name_after_nil_is_nil", op.name == nil)
    op.queuePriority = .high
    r.record("queuePriority", priorityName(op.queuePriority))
    op.qualityOfService = .utility
    r.record("qualityOfService", qosName(op.qualityOfService))
}
