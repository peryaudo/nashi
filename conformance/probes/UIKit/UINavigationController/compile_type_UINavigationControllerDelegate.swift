// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_type_UINavigationControllerDelegate(_ r: Recorder) {
    let _: (any UINavigationControllerDelegate).Type = (any UINavigationControllerDelegate).self
    r.record("compiled", true)
}
