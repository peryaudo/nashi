// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_dateDecodingStrategy(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<JSONDecoder, JSONDecoder.DateDecodingStrategy> = \JSONDecoder.dateDecodingStrategy
    _ = path
    r.record("compiled", true)
}
