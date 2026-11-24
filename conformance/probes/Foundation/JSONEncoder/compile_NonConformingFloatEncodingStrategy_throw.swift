// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case throw.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_NonConformingFloatEncodingStrategy_throw(_ r: Recorder) {
    let v: JSONEncoder.NonConformingFloatEncodingStrategy = JSONEncoder.NonConformingFloatEncodingStrategy.`throw`
    _ = v
    r.record("compiles", true)
}
