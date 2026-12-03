// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLock_try(_ r: Recorder) {
    let f: (NSLock) -> () -> Bool = NSLock.`try`
    _ = f
    r.record("compiled", true)
}
