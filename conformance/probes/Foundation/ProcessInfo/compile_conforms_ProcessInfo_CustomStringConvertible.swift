// SPDX-License-Identifier: Apache-2.0
// ProcessInfo is accepted where CustomStringConvertible is required.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_ProcessInfo_CustomStringConvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_: T.Type) {}
    require(ProcessInfo.self)
    r.record("compiled", true)
}
