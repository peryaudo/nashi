// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SafeAreaInsets_horizontal_edge_values(_ r: Recorder) {
    r.record("raw", HorizontalEdge.allCases.map { Int($0.rawValue) })
    r.record("cases", HorizontalEdge.allCases.map { String(describing: $0) })
    r.record("fromRaw", [Int8(-1), 0, 1, 2].map { HorizontalEdge(rawValue: $0).map { String(describing: $0) } ?? "nil" })
    let sets: [HorizontalEdge.Set] = [.leading, .trailing, .all, HorizontalEdge.Set(.leading), HorizontalEdge.Set(.trailing), []]
    r.record("setRaw", sets.map { Int($0.rawValue) })
    r.record("allContains", [HorizontalEdge.Set.all.contains(.leading), HorizontalEdge.Set.all.contains(.trailing)])
    r.record("leadingContainsTrailing", HorizontalEdge.Set.leading.contains(.trailing))
}
