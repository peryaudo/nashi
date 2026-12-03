// SPDX-License-Identifier: Apache-2.0
// T2 with other inputs: a thread made with Thread(block:) of a block that has a body, kept
// unstarted while another unstarted thread exists: its states, name, stackSize, qualityOfService
// and threadPriority.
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

func probe_Foundation_Threading_t2_unstarted_block_other(_ r: Recorder) {
    let flag = NSLock()
    let t = Thread { flag.lock(); flag.unlock() }
    let other = Thread { }
    _ = other
    func shown(_ s: String?) -> String? {
        guard let s else { return nil }
        return s.contains("0x") ? "<contains 0x>" : s
    }
    r.record("states", [t.isExecuting, t.isFinished, t.isCancelled, t.isMainThread])
    r.record("name_is_nil", t.name == nil)
    r.record("name", shown(t.name))
    r.record("stackSize", t.stackSize)
    r.record("qualityOfService", qosName(t.qualityOfService))
    r.record("threadPriority", t.threadPriority)
}
