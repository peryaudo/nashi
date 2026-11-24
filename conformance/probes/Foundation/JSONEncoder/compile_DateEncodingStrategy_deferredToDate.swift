// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case deferredToDate.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DateEncodingStrategy_deferredToDate(_ r: Recorder) {
    let v: JSONEncoder.DateEncodingStrategy = JSONEncoder.DateEncodingStrategy.deferredToDate
    _ = v
    r.record("compiles", true)
}
