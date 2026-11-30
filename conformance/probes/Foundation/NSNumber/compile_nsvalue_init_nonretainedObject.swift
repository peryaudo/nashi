// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_init_nonretainedObject(_ r: Recorder) {
    let f: (Any?) -> NSValue = NSValue.init(nonretainedObject:)
    _ = f
    r.record("compiled", true)
}
