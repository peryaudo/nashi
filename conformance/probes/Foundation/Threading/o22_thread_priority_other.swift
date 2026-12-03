// SPDX-License-Identifier: Apache-2.0
// O22: the deprecated threadPriority of an operation set to 0.8 and read back.
import Foundation
import ProbeKit

func probe_Foundation_Threading_o22_thread_priority_other(_ r: Recorder) {
    let op = Operation()
    op.threadPriority = 0.8
    r.record("threadPriority", op.threadPriority)
}
