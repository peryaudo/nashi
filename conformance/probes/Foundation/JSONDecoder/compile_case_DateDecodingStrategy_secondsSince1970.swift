// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_DateDecodingStrategy_secondsSince1970(_ r: Recorder) {
    let value: JSONDecoder.DateDecodingStrategy = JSONDecoder.DateDecodingStrategy.secondsSince1970
    var matched = false
    if case .secondsSince1970 = value {
        matched = true
    }
    r.record("matched", matched)
}
