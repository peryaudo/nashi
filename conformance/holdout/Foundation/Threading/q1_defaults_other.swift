// SPDX-License-Identifier: Apache-2.0
// Q1 with other inputs: the properties of a second OperationQueue() made while a first one lives
// and holds a name.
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

func probe_Foundation_Threading_q1_defaults_other(_ r: Recorder) {
    let first = OperationQueue()
    first.name = "probe.Threading.q1.other"
    let queue = OperationQueue()
    r.record("max_is_default", queue.maxConcurrentOperationCount == OperationQueue.defaultMaxConcurrentOperationCount)
    r.record("defaultMaxConcurrentOperationCount", OperationQueue.defaultMaxConcurrentOperationCount)
    r.record("suspended", queue.isSuspended)
    r.record("operationCount", queue.operationCount)
    r.record("operations_empty", queue.operations.isEmpty)
    r.record("underlying_nil", queue.underlyingQueue == nil)
    r.record("qualityOfService", qosName(queue.qualityOfService))
    let name = queue.name
    r.record("name_not_nil_contains_0x_prefix", [name != nil, name?.contains("0x") ?? false, name?.hasPrefix("NSOperationQueue") ?? false])
    _ = first
}
