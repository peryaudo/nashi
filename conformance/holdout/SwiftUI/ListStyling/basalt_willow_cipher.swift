// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_basalt_willow_cipher(_ r: Recorder) {
    var letters = ["a", "b", "c", "d", "e", "f", "g"]
    letters.remove(atOffsets: [2, 3, 6])
    r.record("removed", letters)
    var numbers = Array(10..<18)
    numbers.move(fromOffsets: [0, 5, 7], toOffset: 4)
    r.record("movedMiddle", numbers)
    numbers.move(fromOffsets: IndexSet(integersIn: 2..<5), toOffset: 8)
    r.record("movedLast", numbers)
    numbers.move(fromOffsets: [6], toOffset: 1)
    r.record("movedSingle", numbers)
    let content = ForEach(["x", "y"], id: \.self) { Text($0) }
    r.record("data", content.onMove(perform: nil).data.map { String(describing: $0) })
    r.record("raw", [VerticalEdge.bottom, .top].map { Int($0.rawValue) })
    r.record("sets", [VerticalEdge.Set(.bottom), [.bottom, .top], []].map { Int($0.rawValue) })
    r.record("outOfRange", VerticalEdge(rawValue: 9) == nil)
}
