// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_type_UIBezierPath(_ r: Recorder) {
    let value: UIBezierPath.Type = UIBezierPath.self
    _ = value
    r.record("compiles", true)
}
