// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_DataDecodingStrategy_custom(_ r: Recorder) {
    let make: (@escaping @Sendable (any Decoder) throws -> Data) -> JSONDecoder.DataDecodingStrategy = JSONDecoder.DataDecodingStrategy.custom
    _ = make
    r.record("compiled", true)
}
