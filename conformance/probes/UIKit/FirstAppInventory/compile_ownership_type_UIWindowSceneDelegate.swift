// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_type_UIWindowSceneDelegate(_ r: Recorder) {
    _ = (any UIKit.UIWindowSceneDelegate).self
    r.record("compiles", true)
}
