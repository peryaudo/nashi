// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_jpegData(_ r: Recorder) {
    let _: (UIImage, CGFloat) -> Data? = { $0.jpegData(compressionQuality: $1) }
    r.record("compiles", true)
}
