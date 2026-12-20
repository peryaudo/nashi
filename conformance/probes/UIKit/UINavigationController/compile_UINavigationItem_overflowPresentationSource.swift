// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_overflowPresentationSource(_ r: Recorder) {
    let _: (UINavigationItem) -> (any UIPopoverPresentationControllerSourceItem)? = { $0.overflowPresentationSource }
    r.record("compiled", true)
}
