// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UISceneDelegate(_ r: Recorder) {
    _ = (any UISceneDelegate).self
    let reference = { (value: any UISceneDelegate) -> any NSObjectProtocol in value }
    _ = reference
    r.record("compiles", true)
}
