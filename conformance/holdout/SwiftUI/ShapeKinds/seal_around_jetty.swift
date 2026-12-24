// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_seal_around_jetty(_ r: Recorder) {
    var radii = RectangleCornerRadii(topLeading: 6, topTrailing: 17)
    var shape = UnevenRoundedRectangle(cornerRadii: radii, style: .circular)
    r.record("same", shape.cornerRadii == radii)
    radii.bottomLeading = 8
    r.record("copied", shape.cornerRadii == radii)
    shape.cornerRadii = radii
    r.record("assigned", [Double(shape.cornerRadii.topLeading), Double(shape.cornerRadii.bottomLeading),
                          Double(shape.cornerRadii.bottomTrailing), Double(shape.cornerRadii.topTrailing)])
    r.record("circular", shape.style == .circular)
    r.record("capsuleDefault", Capsule().style == .continuous)
}
