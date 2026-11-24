// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_type_DataDecodingStrategy(_ r: Recorder) {
    let type: JSONDecoder.DataDecodingStrategy.Type = JSONDecoder.DataDecodingStrategy.self
    _ = type
    r.record("compiled", true)
}
