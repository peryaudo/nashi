// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIModalPresentationStyle_custom(_ r: Recorder) {
    let _: UIModalPresentationStyle = .custom
    r.record("compiled", true)
}
