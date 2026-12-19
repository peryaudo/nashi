// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_stored_controller_properties(_ r: Recorder) {
    let vc = UIViewController()
    r.record("initial", [vc.definesPresentationContext, vc.isModalInPresentation, vc.title == nil, vc.nibName == nil, vc.nibBundle == nil])
    vc.definesPresentationContext = true
    vc.isModalInPresentation = true
    vc.title = "Details"
    r.record("flags", [vc.definesPresentationContext, vc.isModalInPresentation])
    r.record("title", vc.title)
}
