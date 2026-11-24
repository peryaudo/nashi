// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case useDefaultKeys.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_KeyEncodingStrategy_useDefaultKeys(_ r: Recorder) {
    let v: JSONEncoder.KeyEncodingStrategy = JSONEncoder.KeyEncodingStrategy.useDefaultKeys
    _ = v
    r.record("compiles", true)
}
