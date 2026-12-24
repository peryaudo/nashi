// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_angle(_ r: Recorder) {
    func isBitwise<T: BitwiseCopyable>(_: T.Type) {}
    func isComparable<T: Comparable>(_: T.Type) {}
    func isEquatable<T: Equatable>(_: T.Type) {}
    func isHashable<T: Hashable>(_: T.Type) {}
    func isSendable<T: Sendable>(_: T.Type) {}
    let reference = {
        var angle = Angle()
        angle = Angle.zero
        angle = Angle.degrees(1)
        angle = Angle.radians(1)
        angle = Angle(degrees: 1)
        angle = Angle(radians: 1)
        angle.degrees = 2
        angle.radians = 2
        let _: Double = angle.degrees
        let _: Double = angle.radians
        let _: Bool = angle < Angle.zero
        isBitwise(Angle.self)
        isComparable(Angle.self)
        isEquatable(Angle.self)
        isHashable(Angle.self)
        isSendable(Angle.self)
    }
    _ = reference
    r.record("compiles", true)
}
