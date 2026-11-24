// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_type_KeyDecodingStrategy(_ r: Recorder) {
    let type: JSONDecoder.KeyDecodingStrategy.Type = JSONDecoder.KeyDecodingStrategy.self
    _ = type
    r.record("compiled", true)
}
