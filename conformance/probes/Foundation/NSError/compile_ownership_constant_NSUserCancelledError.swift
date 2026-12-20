// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

@MainActor
func probe_Foundation_NSError_compile_ownership_constant_NSUserCancelledError(_ r: Recorder) {
    let _: Int = Foundation.NSUserCancelledError
    r.record("compiles", true)
}
