// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSRecursiveLock_conforms_equatable_other(_ r: Recorder) {
    func require<T: Equatable>(_ value: T) -> Bool { true }
    r.record("conforms", require(NSRecursiveLock()))
}
