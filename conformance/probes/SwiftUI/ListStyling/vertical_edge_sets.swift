// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_vertical_edge_sets(_ r: Recorder) {
    r.record("metatype", String(describing: VerticalEdge.Set.RawValue.self))
    r.record("raw", [VerticalEdge.Set.top, .bottom, .all].map { Int($0.rawValue) })
    r.record("fromEdges", VerticalEdge.allCases.map { Int(VerticalEdge.Set($0).rawValue) })
    r.record("unionIsAll", VerticalEdge.Set.top.union(.bottom) == .all)
    r.record("allContains", [VerticalEdge.Set.all.contains(.top), VerticalEdge.Set.all.contains(.bottom)])
    r.record("topContainsBottom", VerticalEdge.Set.top.contains(.bottom))
    r.record("emptyRaw", Int(VerticalEdge.Set([]).rawValue))
    r.record("remade", Int(VerticalEdge.Set(rawValue: 3).rawValue))
}
