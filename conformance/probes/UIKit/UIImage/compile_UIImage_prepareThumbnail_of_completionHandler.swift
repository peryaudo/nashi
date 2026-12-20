// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_prepareThumbnail_of_completionHandler(_ r: Recorder) {
    let _: (UIImage, CGSize, @escaping @Sendable (UIImage?) -> Void) -> Void = { $0.prepareThumbnail(of: $1, completionHandler: $2) }
    r.record("compiles", true)
}
