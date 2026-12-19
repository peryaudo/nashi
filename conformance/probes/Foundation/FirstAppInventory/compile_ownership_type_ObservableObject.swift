// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

@MainActor
func probe_Foundation_FirstAppInventory_compile_ownership_type_ObservableObject(_ r: Recorder) {
    _ = (any Foundation.ObservableObject).self
    r.record("compiles", true)
}
