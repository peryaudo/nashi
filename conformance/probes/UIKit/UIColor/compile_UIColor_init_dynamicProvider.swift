// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_init_dynamicProvider(_ r: Recorder) {
    let _: (@escaping (UITraitCollection) -> UIColor) -> UIColor = { UIColor(dynamicProvider: $0) }
    r.record("compiled", true)
}
