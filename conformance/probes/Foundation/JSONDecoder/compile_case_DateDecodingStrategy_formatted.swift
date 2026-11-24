// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_DateDecodingStrategy_formatted(_ r: Recorder) {
    let make: (DateFormatter) -> JSONDecoder.DateDecodingStrategy = JSONDecoder.DateDecodingStrategy.formatted
    _ = make
    r.record("compiled", true)
}
