// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case convertToString(positiveInfinity:negativeInfinity:nan:) takes three strings.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_NonConformingFloatEncodingStrategy_convertToString(_ r: Recorder) {
    let f: (String, String, String) -> JSONEncoder.NonConformingFloatEncodingStrategy = JSONEncoder.NonConformingFloatEncodingStrategy.convertToString(positiveInfinity:negativeInfinity:nan:)
    _ = f
    r.record("compiles", true)
}
