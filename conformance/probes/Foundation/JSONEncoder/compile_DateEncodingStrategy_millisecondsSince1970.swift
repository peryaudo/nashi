// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case millisecondsSince1970.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DateEncodingStrategy_millisecondsSince1970(_ r: Recorder) {
    let v: JSONEncoder.DateEncodingStrategy = JSONEncoder.DateEncodingStrategy.millisecondsSince1970
    _ = v
    r.record("compiles", true)
}
