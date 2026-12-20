// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_customizationIdentifier(_ r: Recorder) {
    let _: (UINavigationItem) -> String? = { $0.customizationIdentifier }
    let _: (UINavigationItem, String?) -> Void = { $0.customizationIdentifier = $1 }
    r.record("compiled", true)
}
