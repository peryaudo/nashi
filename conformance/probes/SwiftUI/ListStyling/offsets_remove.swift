// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_offsets_remove(_ r: Recorder) {
    let cases: [(String, IndexSet)] = [("none", []), ("first", [0]), ("last", [5]), ("several", [1, 3, 4]),
                                       ("every", IndexSet(integersIn: 0..<6))]
    for (name, offsets) in cases {
        var values = [0, 1, 2, 3, 4, 5]
        values.remove(atOffsets: offsets)
        r.record(name, values)
    }
    var contiguous: ContiguousArray<String> = ["a", "b", "c", "d"]
    contiguous.remove(atOffsets: [0, 2])
    r.record("contiguous", Array(contiguous))
    var slice = [0, 1, 2, 3, 4, 5][2...]
    slice.remove(atOffsets: [1])
    r.record("slice", Array(slice))
    r.record("sliceStart", slice.startIndex)
}
