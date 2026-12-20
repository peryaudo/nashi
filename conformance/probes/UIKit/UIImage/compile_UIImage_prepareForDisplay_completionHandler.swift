// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_prepareForDisplay_completionHandler(_ r: Recorder) {
    let _: (UIImage, @escaping @Sendable (UIImage?) -> Void) -> Void = { $0.prepareForDisplay(completionHandler: $1) }
    r.record("compiles", true)
}
