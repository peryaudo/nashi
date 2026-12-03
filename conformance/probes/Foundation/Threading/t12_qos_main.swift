// SPDX-License-Identifier: Apache-2.0
// T12 (main): qualityOfService of Thread.main.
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

func probe_Foundation_Threading_t12_qos_main(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }

    r.record("qualityOfService", qosName(Thread.main.qualityOfService))
}
