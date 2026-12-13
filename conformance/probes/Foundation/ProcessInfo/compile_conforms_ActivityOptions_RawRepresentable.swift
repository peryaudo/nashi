// SPDX-License-Identifier: Apache-2.0
// ProcessInfo.ActivityOptions is accepted where RawRepresentable is required.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_ActivityOptions_RawRepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_: T.Type) {}
    require(ProcessInfo.ActivityOptions.self)
    r.record("compiled", true)
}
