// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_withConfiguration(_ r: Recorder) {
    let _: (UIImage, UIImage.Configuration) -> UIImage = { $0.withConfiguration($1) }
    r.record("compiles", true)
}
