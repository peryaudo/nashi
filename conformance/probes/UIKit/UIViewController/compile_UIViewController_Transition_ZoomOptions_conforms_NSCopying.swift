// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_conforms_NSCopying(_ r: Recorder) {
    func require0<T: NSCopying>(_ type: T.Type) {}
    require0(UIViewController.Transition.ZoomOptions.self)
    r.record("compiled", true)
}
