// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_type_UIScene_ConnectionOptions(_ r: Recorder) {
    _ = UIKit.UIScene.ConnectionOptions.self
    r.record("compiles", true)
}
