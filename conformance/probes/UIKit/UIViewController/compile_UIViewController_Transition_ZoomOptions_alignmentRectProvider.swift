// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_alignmentRectProvider(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions) -> ((UIViewController.Transition.ZoomOptions.AlignmentRectContext) -> CGRect?)? = { $0.alignmentRectProvider }
    let _: (UIViewController.Transition.ZoomOptions, ((UIViewController.Transition.ZoomOptions.AlignmentRectContext) -> CGRect?)?) -> Void = { $0.alignmentRectProvider = $1 }
    r.record("compiled", true)
}
