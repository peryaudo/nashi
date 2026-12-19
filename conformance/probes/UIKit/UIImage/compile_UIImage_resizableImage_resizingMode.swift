// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_resizableImage_resizingMode(_ r: Recorder) {
    let _: (UIImage, UIEdgeInsets, UIImage.ResizingMode) -> UIImage = { $0.resizableImage(withCapInsets: $1, resizingMode: $2) }
    r.record("compiles", true)
}
