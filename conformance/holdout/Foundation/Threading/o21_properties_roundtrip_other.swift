// SPDX-License-Identifier: Apache-2.0
// O21: name set to "probe.Threading.o21.other" and to nil, queuePriority set to veryLow and
// qualityOfService set to userInitiated read back.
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

func probe_Foundation_Threading_o21_properties_roundtrip_other(_ r: Recorder) {
    let op = Operation()
    op.name = "probe.Threading.o21.other"
    let named = op.name
    op.name = nil
    r.record("name", named)
    r.record("name_after_nil_is_nil", op.name == nil)
    op.queuePriority = .veryLow
    r.record("queuePriority", priorityName(op.queuePriority))
    op.qualityOfService = .userInitiated
    r.record("qualityOfService", qosName(op.qualityOfService))
}
