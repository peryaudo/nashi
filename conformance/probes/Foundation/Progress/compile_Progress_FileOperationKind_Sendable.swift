// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_FileOperationKind_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}; require(Progress.FileOperationKind.self)
    r.record("compiled", true)
}
