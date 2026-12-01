// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_init(_ r: Recorder) {
    let f: () -> NSError = NSError.init
    _ = f
    r.record("compiled", true)
}
