// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_conforms_UIPopoverPresentationControllerSourceItem(_ r: Recorder) {
    func require0<T: UIPopoverPresentationControllerSourceItem>(_ type: T.Type) {}
    require0(UIView.self)
    r.record("compiled", true)
}
