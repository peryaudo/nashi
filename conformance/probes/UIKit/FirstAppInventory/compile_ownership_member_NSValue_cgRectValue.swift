// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit
import Foundation

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_NSValue_cgRectValue(_ r: Recorder) {
    let reference = { (value: Foundation.NSValue) in value.cgRectValue }
    _ = reference
    r.record("compiles", true)
}
