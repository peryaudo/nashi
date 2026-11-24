// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_KeyDecodingStrategy_useDefaultKeys(_ r: Recorder) {
    let value: JSONDecoder.KeyDecodingStrategy = JSONDecoder.KeyDecodingStrategy.useDefaultKeys
    var matched = false
    if case .useDefaultKeys = value {
        matched = true
    }
    r.record("matched", matched)
}
