// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressUserInfoKey(_ r: Recorder) {
    let _: ProgressUserInfoKey.Type = ProgressUserInfoKey.self
    r.record("compiled", true)
}
