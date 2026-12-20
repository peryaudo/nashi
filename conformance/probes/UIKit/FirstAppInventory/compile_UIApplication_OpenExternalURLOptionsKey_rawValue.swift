// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_OpenExternalURLOptionsKey_rawValue(_ r: Recorder) {
    let reference = { (value: UIApplication.OpenExternalURLOptionsKey) -> String in value.rawValue }
    _ = reference
    r.record("compiles", true)
}
