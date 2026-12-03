// SPDX-License-Identifier: Apache-2.0
// M2: qualityOfService of the main queue set to background reads back which level; then it is set
// back to the value read first.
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

func probe_Foundation_Threading_m2_main_qos_set(_ r: Recorder) {
    let main = OperationQueue.main
    let first = main.qualityOfService
    main.qualityOfService = .background
    let after = main.qualityOfService
    main.qualityOfService = first
    r.record("before", qosName(first))
    r.record("after_set", qosName(after))
}
