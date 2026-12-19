// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_secondaryLabel(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.secondaryLabel }
    r.record("compiled", true)
}
