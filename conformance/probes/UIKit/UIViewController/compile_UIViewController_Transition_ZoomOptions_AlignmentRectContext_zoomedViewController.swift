// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_AlignmentRectContext_zoomedViewController(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions.AlignmentRectContext) -> UIViewController = { $0.zoomedViewController }
    r.record("compiled", true)
}
