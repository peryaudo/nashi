// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_case_NonConformingFloatDecodingStrategy_convertFromString(_ r: Recorder) {
    let make: (String, String, String) -> JSONDecoder.NonConformingFloatDecodingStrategy = JSONDecoder.NonConformingFloatDecodingStrategy.convertFromString(positiveInfinity:negativeInfinity:nan:)
    _ = make
    r.record("compiled", true)
}
