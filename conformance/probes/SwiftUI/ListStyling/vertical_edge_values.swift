// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_vertical_edge_values(_ r: Recorder) {
    r.record("metatype", String(describing: VerticalEdge.RawValue.self))
    r.record("top", Int(VerticalEdge.top.rawValue))
    r.record("bottom", Int(VerticalEdge.bottom.rawValue))
    r.record("allCases", VerticalEdge.allCases.map { String(describing: $0) })
    r.record("made", (-1...3).map { raw -> String in
        VerticalEdge(rawValue: Int8(raw)).map { String(describing: $0) } ?? "nil"
    })
    let data = try? JSONEncoder().encode([VerticalEdge.top, VerticalEdge.bottom])
    r.record("encoded", data.map { String(decoding: $0, as: UTF8.self) })
    let decoded = data.flatMap { try? JSONDecoder().decode([VerticalEdge].self, from: $0) }
    r.record("roundTrips", decoded == [.top, .bottom])
}
