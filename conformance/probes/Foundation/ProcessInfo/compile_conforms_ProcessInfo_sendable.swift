// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_ProcessInfo_sendable(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ProcessInfo.self))
    r.record("compiled", true)
}
