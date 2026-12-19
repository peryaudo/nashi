// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UISceneConfiguration_init(_ r: Recorder) {
    let reference = { UIKit.UISceneConfiguration(name: nil, sessionRole: .windowApplication) }
    _ = reference
    r.record("compiles", true)
}
