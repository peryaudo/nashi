// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_bool_init_unlabelled(_ r: Recorder) {
    let f: (NSNumber) -> Bool = Bool.init(_:)
    _ = f
    r.record("compiled", true)
}
