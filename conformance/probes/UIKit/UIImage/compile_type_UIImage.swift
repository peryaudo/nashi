// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_type_UIImage(_ r: Recorder) {
    let _ = UIImage.self
    r.record("compiles", true)
}
