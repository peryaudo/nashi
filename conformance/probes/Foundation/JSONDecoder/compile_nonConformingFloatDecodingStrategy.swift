// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_nonConformingFloatDecodingStrategy(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<JSONDecoder, JSONDecoder.NonConformingFloatDecodingStrategy> = \JSONDecoder.nonConformingFloatDecodingStrategy
    _ = path
    r.record("compiled", true)
}
