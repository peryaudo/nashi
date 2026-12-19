// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_conformances_UIBezierPath_coding(_ r: Recorder) {
    func need<T: NSCoding & NSCopying & NSSecureCoding>(_: T.Type) {}
    need(UIBezierPath.self)
    r.record("compiles", true)
}
