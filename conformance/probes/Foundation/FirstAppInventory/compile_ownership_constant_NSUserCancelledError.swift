// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

@MainActor
func probe_Foundation_FirstAppInventory_compile_ownership_constant_NSUserCancelledError(_ r: Recorder) {
    let reference: Int = Foundation.NSUserCancelledError
    _ = reference
    r.record("compiles", true)
}
