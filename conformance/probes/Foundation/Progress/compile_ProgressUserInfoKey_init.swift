// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressUserInfoKey_init(_ r: Recorder) {
    let _: ProgressUserInfoKey = ProgressUserInfoKey("probe")
    r.record("compiled", true)
}
