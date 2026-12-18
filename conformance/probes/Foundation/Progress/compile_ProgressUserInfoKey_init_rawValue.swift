// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressUserInfoKey_init_rawValue(_ r: Recorder) {
    let _: ProgressUserInfoKey = ProgressUserInfoKey(rawValue: "probe")
    r.record("compiled", true)
}
