// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIModalPresentationStyle_formSheet(_ r: Recorder) {
    let _: UIModalPresentationStyle = .formSheet
    r.record("compiled", true)
}
