// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_default_view_properties(_ r: Recorder) {
    let controller = UIViewController()
    let view = controller.view!
    r.record("frame", view.frame, as: .geometry)
    r.record("mask", view.autoresizingMask.rawValue)
    r.record("backgroundAbsent", view.backgroundColor == nil)
}
