// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QueuePriority_conforms_bitwisecopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Operation.QueuePriority.self))
}
