// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_type_DateDecodingStrategy(_ r: Recorder) {
    let type: JSONDecoder.DateDecodingStrategy.Type = JSONDecoder.DateDecodingStrategy.self
    _ = type
    r.record("compiled", true)
}
