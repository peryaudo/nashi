// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_compile_offset_methods(_ r: Recorder) {
    var values = [1, 2, 3]
    let move: (inout [Int], IndexSet, Int) -> Void = { $0.move(fromOffsets: $1, toOffset: $2) }
    let remove: (inout [Int], IndexSet) -> Void = { $0.remove(atOffsets: $1) }
    move(&values, IndexSet(), 0)
    remove(&values, IndexSet())
    r.record("compiles", values)
}
