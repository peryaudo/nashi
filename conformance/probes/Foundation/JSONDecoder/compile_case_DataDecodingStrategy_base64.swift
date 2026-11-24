// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_DataDecodingStrategy_base64(_ r: Recorder) {
    let value: JSONDecoder.DataDecodingStrategy = JSONDecoder.DataDecodingStrategy.base64
    var matched = false
    if case .base64 = value {
        matched = true
    }
    r.record("matched", matched)
}
