// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_conformances_UIViewController_ShowDetailTargetDidChangeMessage(_ r: Recorder) {
    func require0<T: SendableMetatype>(_ type: T.Type) {}
    require0(UIViewController.ShowDetailTargetDidChangeMessage.self)
    r.record("compiled", true)
}
