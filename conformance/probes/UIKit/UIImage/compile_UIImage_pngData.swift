// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_pngData(_ r: Recorder) {
    let _: (UIImage) -> Data? = { $0.pngData() }
    r.record("compiles", true)
}
