// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_type_UIImageReader(_ r: Recorder) {
    let _ = UIImageReader.self
    r.record("compiles", true)
}
