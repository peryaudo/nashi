// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressKind_SendableMetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_: T.Type) {}; require(ProgressKind.self)
    r.record("compiled", true)
}
