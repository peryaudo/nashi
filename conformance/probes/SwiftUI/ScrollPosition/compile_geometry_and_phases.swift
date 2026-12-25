// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

private func requireGeometry<T: CustomDebugStringConvertible & Equatable & Sendable>(_: T.Type) {}
private func requirePhase<T: BitwiseCopyable & CustomDebugStringConvertible & Hashable & Sendable>(_: T.Type) {}

@MainActor
func probe_SwiftUI_ScrollPosition_compile_geometry_and_phases(_ r: Recorder) {
    requireGeometry(ScrollGeometry.self)
    requirePhase(ScrollPhase.self)
    let reference = { (geometry: ScrollGeometry, context: ScrollPhaseChangeContext) in
        var copy = geometry
        copy.contentOffset = .zero
        copy.contentSize = .zero
        copy.contentInsets = EdgeInsets()
        copy.containerSize = .zero
        let _: CGRect = copy.bounds
        let _: CGRect = copy.visibleRect
        let _: ScrollGeometry = context.geometry
        let _: CGVector? = context.velocity
    }
    _ = reference
    let _: (ScrollPhase) -> Int = { phase in
        switch phase {
        case .idle: return 0
        case .tracking: return 1
        case .interacting: return 2
        case .decelerating: return 3
        case .animating: return 4
        }
    }
    r.record("compiles", true)
}
