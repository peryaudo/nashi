// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_conforms_UIResponderStandardEditActions(_ r: Recorder) {
    func require0<T: UIResponderStandardEditActions>(_ type: T.Type) {}
    require0(UIViewController.self)
    r.record("compiled", true)
}
