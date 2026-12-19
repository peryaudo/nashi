// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_corner_values(_ r: Recorder) {
    let corners: [UIRectCorner] = [.topLeft, .topRight, .bottomLeft, .bottomRight, .allCorners]
    r.record("rawValues", corners.map { $0.rawValue })
    r.record("union", UIRectCorner([.topLeft, .topRight, .bottomLeft, .bottomRight]) == .allCorners)
    r.record("unknown", UIRectCorner(rawValue: 1 << 8).rawValue)
}
