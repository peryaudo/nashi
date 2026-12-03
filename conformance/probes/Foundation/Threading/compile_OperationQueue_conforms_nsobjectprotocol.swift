// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_OperationQueue_conforms_nsobjectprotocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(OperationQueue.self))
}
