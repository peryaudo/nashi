// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_configuration(_ r: Recorder) {
    let _: (UIImage) -> UIImage.Configuration? = { $0.configuration }
    r.record("compiles", true)
}
