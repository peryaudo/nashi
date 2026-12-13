// SPDX-License-Identifier: Apache-2.0
// ProcessInfo is accepted where CustomDebugStringConvertible is required.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_ProcessInfo_CustomDebugStringConvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_: T.Type) {}
    require(ProcessInfo.self)
    r.record("compiled", true)
}
