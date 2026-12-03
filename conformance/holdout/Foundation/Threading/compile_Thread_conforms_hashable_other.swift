// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_conforms_hashable_other(_ r: Recorder) {
    func require<T: Hashable>(_ value: T) -> Bool { true }
    let thread = Thread()
    r.record("conforms", require(thread))
}
