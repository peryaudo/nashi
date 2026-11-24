// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_type_NonConformingFloatDecodingStrategy(_ r: Recorder) {
    let type: JSONDecoder.NonConformingFloatDecodingStrategy.Type = JSONDecoder.NonConformingFloatDecodingStrategy.self
    _ = type
    r.record("compiled", true)
}
