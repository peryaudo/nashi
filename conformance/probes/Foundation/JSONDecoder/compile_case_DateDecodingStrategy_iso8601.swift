// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_DateDecodingStrategy_iso8601(_ r: Recorder) {
    let value: JSONDecoder.DateDecodingStrategy = JSONDecoder.DateDecodingStrategy.iso8601
    var matched = false
    if case .iso8601 = value {
        matched = true
    }
    r.record("matched", matched)
}
