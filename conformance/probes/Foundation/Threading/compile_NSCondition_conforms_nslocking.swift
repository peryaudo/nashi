// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_conforms_nslocking(_ r: Recorder) {
    func require<T: NSLocking>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCondition.self))
}
