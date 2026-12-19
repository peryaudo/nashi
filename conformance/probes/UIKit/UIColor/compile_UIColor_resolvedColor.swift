// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_resolvedColor(_ r: Recorder) {
    let _: (UIColor, UITraitCollection) -> UIColor = { $0.resolvedColor(with: $1) }
    r.record("compiled", true)
}
