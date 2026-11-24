// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_NonConformingFloatDecodingStrategy_throw(_ r: Recorder) {
    let value: JSONDecoder.NonConformingFloatDecodingStrategy = JSONDecoder.NonConformingFloatDecodingStrategy.`throw`
    var matched = false
    if case .`throw` = value {
        matched = true
    }
    r.record("matched", matched)
}
