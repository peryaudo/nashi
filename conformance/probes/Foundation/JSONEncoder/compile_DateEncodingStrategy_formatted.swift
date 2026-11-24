// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case formatted(_:) takes a DateFormatter.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DateEncodingStrategy_formatted(_ r: Recorder) {
    let f: (DateFormatter) -> JSONEncoder.DateEncodingStrategy = JSONEncoder.DateEncodingStrategy.formatted
    _ = f
    r.record("compiles", true)
}
