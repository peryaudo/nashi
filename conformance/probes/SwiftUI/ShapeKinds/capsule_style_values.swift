// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_capsule_style_values(_ r: Recorder) {
    var capsule = Capsule()
    r.record("defaultContinuous", capsule.style == .continuous)
    capsule.style = .circular
    r.record("setCircular", capsule.style == .circular)
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    r.record("pathFollows", capsule.path(in: rect) == Capsule(style: .circular).path(in: rect))
    r.record("stylesDiffer", capsule.path(in: rect) == Capsule(style: .continuous).path(in: rect))
}
