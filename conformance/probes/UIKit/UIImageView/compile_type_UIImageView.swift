// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_type_UIImageView(_ r: Recorder) {
    let _: UIImageView.Type = UIImageView.self
    r.record("compiled", true)
}
