// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case convertToSnakeCase.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_KeyEncodingStrategy_convertToSnakeCase(_ r: Recorder) {
    let v: JSONEncoder.KeyEncodingStrategy = JSONEncoder.KeyEncodingStrategy.convertToSnakeCase
    _ = v
    r.record("compiles", true)
}
