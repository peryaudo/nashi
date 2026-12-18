// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressUserInfoKey_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}; require(ProgressUserInfoKey.self)
    r.record("compiled", true)
}
