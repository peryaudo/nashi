// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_zoom_options_sourceBarButtonItemProvider(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions?, @escaping (UIViewController.Transition.ZoomSourceViewProviderContext) -> UIBarButtonItem?) -> UIViewController.Transition = { UIViewController.Transition.zoom(options: $0, sourceBarButtonItemProvider: $1) }
    r.record("compiled", true)
}
