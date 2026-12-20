// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_edge_values(_ r: Recorder) {
    r.record("cases", Edge.allCases.map { Int($0.rawValue) })
    r.record("outside", [Edge(rawValue: -1) == nil, Edge(rawValue: 4) == nil])
}
