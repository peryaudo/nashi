// SPDX-License-Identifier: Apache-2.0
// OperatingSystemVersion is accepted where BitwiseCopyable is required.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_OperatingSystemVersion_BitwiseCopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_: T.Type) {}
    require(OperatingSystemVersion.self)
    r.record("compiled", true)
}
