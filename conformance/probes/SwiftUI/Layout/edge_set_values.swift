// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_edge_set_values(_ r: Recorder) {
    let members: [Edge.Set] = [.top, .leading, .bottom, .trailing, .horizontal, .vertical, .all]
    r.record("raw", members.map { Int($0.rawValue) })
    r.record("converted", Edge.allCases.map { Int(Edge.Set($0).rawValue) })
    r.record("unions", [Edge.Set.leading.union(.trailing) == .horizontal, Edge.Set.top.union(.bottom) == .vertical, Edge.Set.horizontal.union(.vertical) == .all])
    r.record("contains", members.map { Edge.Set.all.contains($0) })
}
