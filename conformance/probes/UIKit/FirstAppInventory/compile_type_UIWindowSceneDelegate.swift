// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UIWindowSceneDelegate(_ r: Recorder) {
    _ = (any UIWindowSceneDelegate).self
    let reference = { (value: any UIWindowSceneDelegate) -> any UISceneDelegate in value }
    _ = reference
    r.record("compiles", true)
}
