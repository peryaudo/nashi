// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private func needs<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & SetAlgebra & Sendable & SendableMetatype>(_ type: T.Type) {}

@MainActor
func probe_SwiftUI_ListStyling_compile_vertical_edge_set(_ r: Recorder) {
    let sets: [VerticalEdge.Set] = [.top, .bottom, .all, VerticalEdge.Set(.top), [.top, .bottom]]
    let raw: VerticalEdge.Set.RawValue = 0
    let made = VerticalEdge.Set(rawValue: raw)
    let back: (VerticalEdge.Set) -> Int8 = { $0.rawValue }
    needs(VerticalEdge.Set.self)
    r.record("compiles", sets.count)
    _ = (made, back)
}
