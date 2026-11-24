// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_DataDecodingStrategy_deferredToData(_ r: Recorder) {
    let value: JSONDecoder.DataDecodingStrategy = JSONDecoder.DataDecodingStrategy.deferredToData
    var matched = false
    if case .deferredToData = value {
        matched = true
    }
    r.record("matched", matched)
}
