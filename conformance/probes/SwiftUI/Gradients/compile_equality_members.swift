// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_equality_members(_ r: Recorder) {
    let reference = {
        func members<T: Hashable>(_ a: T, _ b: T) {
            var hasher = Hasher()
            a.hash(into: &hasher)
            _ = a == b
        }
        let point = UnitPoint(x: 0, y: 1)
        _ = point == point
        var hasher = Hasher()
        point.hash(into: &hasher)
        let stop = Gradient.Stop(color: Color.black, location: 0)
        _ = stop == stop
        stop.hash(into: &hasher)
        let gradient = Gradient(stops: [stop])
        _ = gradient == gradient
        gradient.hash(into: &hasher)
        members(point, point)
    }
    _ = reference
    r.record("compiles", true)
}
