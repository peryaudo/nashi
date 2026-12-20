// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_named_inBundle_compatibleWithTraitCollection(_ r: Recorder) {
    let _: (String, Bundle?, UITraitCollection?) -> UIImage? = UIImage.init(named:in:compatibleWith:)
    r.record("compiles", true)
}
