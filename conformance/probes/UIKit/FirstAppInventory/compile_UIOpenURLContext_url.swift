// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIOpenURLContext_url(_ r: Recorder) {
    let reference = { (value: UIOpenURLContext) -> URL in value.url }
    _ = reference
    r.record("compiles", true)
}
