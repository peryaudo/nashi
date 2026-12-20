// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UISceneConfiguration_delegateClass(_ r: Recorder) {
    let reference = { (value: UISceneConfiguration, replacement: AnyClass?) -> AnyClass? in
        value.delegateClass = replacement
        return value.delegateClass
    }
    _ = reference
    r.record("compiles", true)
}
