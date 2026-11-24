// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case base64.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DataEncodingStrategy_base64(_ r: Recorder) {
    let v: JSONEncoder.DataEncodingStrategy = JSONEncoder.DataEncodingStrategy.base64
    _ = v
    r.record("compiles", true)
}
