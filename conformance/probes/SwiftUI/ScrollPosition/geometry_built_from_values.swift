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
func probe_SwiftUI_ScrollPosition_geometry_built_from_values(_ r: Recorder) {
    let cases = [
        ScrollGeometry(contentOffset: CGPoint(x: 0, y: 120), contentSize: CGSize(width: 300, height: 900),
                       contentInsets: EdgeInsets(top: 40, leading: 0, bottom: 20, trailing: 0),
                       containerSize: CGSize(width: 300, height: 500)),
        ScrollGeometry(contentOffset: CGPoint(x: -15, y: -60), contentSize: CGSize(width: 100, height: 80),
                       contentInsets: EdgeInsets(top: 10, leading: 5, bottom: 15, trailing: 25),
                       containerSize: CGSize(width: 200, height: 400)),
    ]
    for (index, geometry) in cases.enumerated() {
        r.record("bounds\(index)", numbers(geometry.bounds), as: .geometry)
        r.record("visible\(index)", numbers(geometry.visibleRect), as: .geometry)
        var moved = geometry
        moved.contentOffset.y += 7
        moved.containerSize.height -= 30
        r.record("movedBounds\(index)", numbers(moved.bounds), as: .geometry)
        r.record("movedVisible\(index)", numbers(moved.visibleRect), as: .geometry)
        r.record("equal\(index)", [geometry == geometry, geometry == moved, geometry == cases[1 - index]])
        r.record("described\(index)", [String(describing: geometry), geometry.debugDescription])
    }
}
