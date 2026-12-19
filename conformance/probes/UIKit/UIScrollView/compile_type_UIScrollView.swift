// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_type_UIScrollView(_ r: Recorder) {
    let _: UIView.Type = UIScrollView.self
    r.record("compiled", true)
}
