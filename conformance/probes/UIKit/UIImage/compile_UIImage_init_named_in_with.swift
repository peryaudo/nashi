// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_named_in_with(_ r: Recorder) {
    let _: (String, Bundle?, UIImage.Configuration?) -> UIImage? = { UIImage(named: $0, in: $1, with: $2) }
    r.record("compiles", true)
}
