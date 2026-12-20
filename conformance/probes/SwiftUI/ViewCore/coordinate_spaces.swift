// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_coordinate_spaces(_ r: Recorder) {
    let values: [CoordinateSpace] = [.global, .local, .named("a"), .named("b"), .named("a")]
    r.record("global", values.map { $0.isGlobal })
    r.record("local", values.map { $0.isLocal })
    r.record("equalNamed", values[2] == values[4])
    r.record("unique", Set(values).count)
    r.record("protocolGlobal", GlobalCoordinateSpace().coordinateSpace == .global)
    r.record("protocolLocal", LocalCoordinateSpace().coordinateSpace == .local)
}
