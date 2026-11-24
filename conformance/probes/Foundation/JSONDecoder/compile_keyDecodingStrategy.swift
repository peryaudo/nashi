// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_keyDecodingStrategy(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<JSONDecoder, JSONDecoder.KeyDecodingStrategy> = \JSONDecoder.keyDecodingStrategy
    _ = path
    r.record("compiled", true)
}
