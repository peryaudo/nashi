// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_DateDecodingStrategy_deferredToDate(_ r: Recorder) {
    let value: JSONDecoder.DateDecodingStrategy = JSONDecoder.DateDecodingStrategy.deferredToDate
    var matched = false
    if case .deferredToDate = value {
        matched = true
    }
    r.record("matched", matched)
}
