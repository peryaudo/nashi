// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_OpenExternalURLOptionsKey_init_rawValue(_ r: Recorder) {
    let reference = { (value: String) -> UIApplication.OpenExternalURLOptionsKey in UIApplication.OpenExternalURLOptionsKey(rawValue: value) }
    _ = reference
    r.record("compiles", true)
}
