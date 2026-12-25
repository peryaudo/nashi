// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

private func rounded(_ value: CGFloat) -> Double {
    (Double(value) * 1000).rounded() / 1000 + 0
}

private func numbers(_ rect: CGRect) -> [Double] {
    [rounded(rect.minX), rounded(rect.minY), rounded(rect.width), rounded(rect.height)]
}

private func describe(_ position: ScrollPosition) -> String {
    var parts: [String] = []
    let edge: String = position.edge.map { String(describing: $0) } ?? "nil"
    parts.append("edge=\(edge)")
    let point: String = position.point.map { "(\(rounded($0.x)),\(rounded($0.y)))" } ?? "nil"
    parts.append("point=\(point)")
    if #available(iOS 26.0, *) {
        let x: String = position.x.map { "\(rounded($0))" } ?? "nil"
        let y: String = position.y.map { "\(rounded($0))" } ?? "nil"
        parts.append("x=\(x)")
        parts.append("y=\(y)")
    }
    if let number = position.viewID(type: Int.self) {
        parts.append("viewID=\(number)")
    } else {
        parts.append(position.viewID == nil ? "viewID=nil" : "viewID=other")
    }
    parts.append("user=\(position.isPositionedByUser)")
    return parts.joined(separator: " ")
}

@MainActor
func probe_SwiftUI_ScrollPosition_amber_thistle_marker_count(_ r: Recorder) {
    var position = ScrollPosition(idType: String.self)
    r.record("start", describe(position))
    position.scrollTo(point: CGPoint(x: -7, y: 135))
    r.record("point", describe(position))
    position.isPositionedByUser = true
    r.record("user", describe(position))
    position.scrollTo(edge: .top)
    r.record("top", describe(position))
    position.scrollTo(id: "kite", anchor: .trailing)
    r.record("id", describe(position))
    r.record("equal", [position == ScrollPosition(id: "kite"), position == ScrollPosition(id: "kite", anchor: .trailing),
                       ScrollPosition(x: 8) == ScrollPosition(x: 8), ScrollPosition(edge: .leading) == ScrollPosition(edge: .trailing)])
}
