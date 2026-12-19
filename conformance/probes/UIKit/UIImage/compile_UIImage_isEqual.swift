// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_isEqual(_ r: Recorder) {
    let _: (UIImage, Any?) -> Bool = { $0.isEqual($1) }
    r.record("compiles", true)
}
