// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case secondsSince1970.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DateEncodingStrategy_secondsSince1970(_ r: Recorder) {
    let v: JSONEncoder.DateEncodingStrategy = JSONEncoder.DateEncodingStrategy.secondsSince1970
    _ = v
    r.record("compiles", true)
}
