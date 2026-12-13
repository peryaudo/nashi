// SPDX-License-Identifier: Apache-2.0
// K3: NSTextCheckingResult where Sendable is required; the diagnostic is the answer.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k3_result_sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
