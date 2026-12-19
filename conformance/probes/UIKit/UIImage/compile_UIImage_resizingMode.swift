// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_resizingMode(_ r: Recorder) {
    let _: (UIImage) -> UIImage.ResizingMode = { $0.resizingMode }
    r.record("compiles", true)
}
