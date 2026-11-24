// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case iso8601.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DateEncodingStrategy_iso8601(_ r: Recorder) {
    let v: JSONEncoder.DateEncodingStrategy = JSONEncoder.DateEncodingStrategy.iso8601
    _ = v
    r.record("compiles", true)
}
