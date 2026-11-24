// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_KeyDecodingStrategy_convertFromSnakeCase(_ r: Recorder) {
    let value: JSONDecoder.KeyDecodingStrategy = JSONDecoder.KeyDecodingStrategy.convertFromSnakeCase
    var matched = false
    if case .convertFromSnakeCase = value {
        matched = true
    }
    r.record("matched", matched)
}
