// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_constant_NSCocoaErrorDomain(_ r: Recorder) {
    let value: String = NSCocoaErrorDomain
    _ = value
    r.record("compiled", true)
}
