// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLock_conforms_sendable_other(_ r: Recorder) {
    func require<T: Sendable>(_ value: T) -> Bool { true }
    r.record("conforms", require(NSLock()))
}
