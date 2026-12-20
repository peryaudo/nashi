// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

@MainActor
func probe_Foundation_FirstAppInventory_compile_ownership_member_NSValue_cgRectValue(_ r: Recorder) {
    let reference = { (value: Foundation.NSValue) in value.cgRectValue }
    _ = reference
    r.record("compiles", true)
}
