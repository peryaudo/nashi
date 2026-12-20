// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_type_UIBarButtonItemGroup(_ r: Recorder) {
    let _: UIBarButtonItemGroup.Type = UIBarButtonItemGroup.self
    r.record("compiled", true)
}
