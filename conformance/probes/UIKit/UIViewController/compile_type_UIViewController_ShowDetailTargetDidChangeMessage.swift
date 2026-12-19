// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_type_UIViewController_ShowDetailTargetDidChangeMessage(_ r: Recorder) {
    let _: UIViewController.ShowDetailTargetDidChangeMessage.Type = UIViewController.ShowDetailTargetDidChangeMessage.self
    r.record("compiled", true)
}
