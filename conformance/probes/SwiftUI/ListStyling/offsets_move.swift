// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_offsets_move(_ r: Recorder) {
    let cases: [(String, IndexSet, Int)] = [
        ("toStart", [1, 3], 0), ("toEnd", [1, 3], 6), ("inside", [1, 4], 2), ("onMoved", [1, 4], 4),
        ("ownOffset", [2], 2), ("nextOffset", [2], 3), ("twoAhead", [2], 4), ("nothing", [], 3),
        ("every", IndexSet(integersIn: 0..<6), 3)
    ]
    for (name, offsets, destination) in cases {
        var values = [0, 1, 2, 3, 4, 5]
        values.move(fromOffsets: offsets, toOffset: destination)
        r.record(name, values)
    }
}
