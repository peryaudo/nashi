// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireAll<T: Comparable & Hashable & Sendable & BitwiseCopyable>(_ value: T) {}

@MainActor
func probe_SwiftUI_ViewEffects_compile_angle_members(_ r: Recorder) {
    var angle = Angle()
    angle = Angle.zero
    angle = .degrees(10)
    angle = .radians(1)
    angle = Angle(degrees: 20)
    angle = Angle(radians: 2)
    angle.degrees = 30
    let degrees: Double = angle.degrees
    angle.radians = 1
    let radians: Double = angle.radians
    requireAll(angle)
    _ = (degrees, radians)
    r.record("compiles", true)
}
