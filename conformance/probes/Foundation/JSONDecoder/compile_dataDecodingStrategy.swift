// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_dataDecodingStrategy(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<JSONDecoder, JSONDecoder.DataDecodingStrategy> = \JSONDecoder.dataDecodingStrategy
    _ = path
    r.record("compiled", true)
}
