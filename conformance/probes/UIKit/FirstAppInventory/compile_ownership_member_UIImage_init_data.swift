// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit
import Foundation

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UIImage_init_data(_ r: Recorder) {
    let reference = { (data: Foundation.Data) in UIKit.UIImage(data: data) }
    _ = reference
    r.record("compiles", true)
}
