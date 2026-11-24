// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case deferredToData.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DataEncodingStrategy_deferredToData(_ r: Recorder) {
    let v: JSONEncoder.DataEncodingStrategy = JSONEncoder.DataEncodingStrategy.deferredToData
    _ = v
    r.record("compiles", true)
}
