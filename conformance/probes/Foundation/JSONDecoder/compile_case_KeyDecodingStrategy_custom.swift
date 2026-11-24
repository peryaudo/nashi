// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_KeyDecodingStrategy_custom(_ r: Recorder) {
    let make: (@escaping @Sendable ([any CodingKey]) -> any CodingKey) -> JSONDecoder.KeyDecodingStrategy = JSONDecoder.KeyDecodingStrategy.custom
    _ = make
    r.record("compiled", true)
}
