// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireAll<T: Hashable & Sendable & BitwiseCopyable>(_ value: T) {}

@MainActor
func probe_SwiftUI_ViewEffects_compile_unit_point_members(_ r: Recorder) {
    let named: [UnitPoint] = [.zero, .center, .leading, .trailing, .top, .bottom,
                              .topLeading, .topTrailing, .bottomLeading, .bottomTrailing]
    var point = UnitPoint()
    point = UnitPoint(x: 0.25, y: 0.75)
    let x: CGFloat = point.x
    point.x = x
    let y: CGFloat = point.y
    point.y = y
    requireAll(point)
    _ = named
    r.record("compiles", true)
}
