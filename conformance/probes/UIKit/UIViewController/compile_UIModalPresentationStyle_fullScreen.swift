// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIModalPresentationStyle_fullScreen(_ r: Recorder) {
    let _: UIModalPresentationStyle = .fullScreen
    r.record("compiled", true)
}
