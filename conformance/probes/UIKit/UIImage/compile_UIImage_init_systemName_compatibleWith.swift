// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_systemName_compatibleWith(_ r: Recorder) {
    let _: (String, UITraitCollection?) -> UIImage? = { UIImage(systemName: $0, compatibleWith: $1) }
    r.record("compiles", true)
}
