// SPDX-License-Identifier: Apache-2.0
// ProcessInfo is accepted where NSObjectProtocol is required.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_ProcessInfo_NSObjectProtocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_: T.Type) {}
    require(ProcessInfo.self)
    r.record("compiled", true)
}
