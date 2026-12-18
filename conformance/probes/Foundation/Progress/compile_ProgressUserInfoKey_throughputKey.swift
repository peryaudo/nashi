// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_ProgressUserInfoKey_throughputKey(_ r: Recorder) {
    let _: ProgressUserInfoKey = ProgressUserInfoKey.throughputKey
    r.record("compiled", true)
}
