// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private func needs<T: BitwiseCopyable & CaseIterable & Codable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_ type: T.Type) {}

@MainActor
func probe_SwiftUI_ListStyling_compile_vertical_edge(_ r: Recorder) {
    let edges: [VerticalEdge] = VerticalEdge.allCases
    let all: VerticalEdge.AllCases = edges
    let raw: VerticalEdge.RawValue = 0
    let made: VerticalEdge? = VerticalEdge(rawValue: raw)
    let back: (VerticalEdge) -> Int8 = { $0.rawValue }
    needs(VerticalEdge.self)
    r.record("compiles", all.contains(.top) && all.contains(.bottom))
    _ = (made, back)
}
