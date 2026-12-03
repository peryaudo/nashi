// SPDX-License-Identifier: Apache-2.0
// M1: OperationQueue.main read twice is one object; its maxConcurrentOperationCount,
// qualityOfService, name, and whether its underlyingQueue is the main dispatch queue.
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

func probe_Foundation_Threading_m1_main_properties(_ r: Recorder) {
    let main = OperationQueue.main
    r.record("same", main === OperationQueue.main)
    r.record("maxConcurrentOperationCount", main.maxConcurrentOperationCount)
    r.record("qualityOfService", qosName(main.qualityOfService))
    let name = main.name
    r.record("name_nil_contains_0x", [name == nil, name?.contains("0x") ?? false])
    r.record("name", (name?.contains("0x") ?? true) ? nil : name)
    r.record("underlying_is_main", main.underlyingQueue === DispatchQueue.main)
}
