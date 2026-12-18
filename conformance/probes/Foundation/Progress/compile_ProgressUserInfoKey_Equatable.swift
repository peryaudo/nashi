// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressUserInfoKey_Equatable(_ r: Recorder) {
    func require<T: Equatable>(_: T.Type) {}; require(ProgressUserInfoKey.self)
    r.record("compiled", true)
}
