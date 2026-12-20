// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_windows(_ r: Recorder) {
    let reference = { (value: UIApplication) -> [UIWindow] in value.windows }
    _ = reference
    r.record("compiles", true)
}
