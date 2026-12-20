// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_checkmark(_ r: Recorder) {
    let _: () -> UIImage = { UIImage.checkmark }
    r.record("compiles", true)
}
