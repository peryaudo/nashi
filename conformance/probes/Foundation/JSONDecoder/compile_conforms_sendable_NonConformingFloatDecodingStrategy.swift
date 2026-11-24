// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_conforms_sendable_NonConformingFloatDecodingStrategy(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(JSONDecoder.NonConformingFloatDecodingStrategy.self))
}
