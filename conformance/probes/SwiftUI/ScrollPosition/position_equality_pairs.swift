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
func probe_SwiftUI_ScrollPosition_position_equality_pairs(_ r: Recorder) {
    let typed = ScrollPosition(idType: Int.self)
    var scrolledTop = typed
    scrolledTop.scrollTo(edge: .top)
    var scrolledPoint = typed
    scrolledPoint.scrollTo(point: CGPoint(x: 0, y: 50))
    var scrolledID = typed
    scrolledID.scrollTo(id: 5)
    var twice = scrolledTop
    twice.scrollTo(edge: .top)
    var back = scrolledTop
    back.scrollTo(edge: .bottom)
    back.scrollTo(edge: .top)
    r.record("fresh", [typed == ScrollPosition(idType: Int.self), typed == ScrollPosition(idType: String.self),
                       typed == ScrollPosition()])
    r.record("edges", [ScrollPosition(edge: .top) == ScrollPosition(edge: .top),
                       ScrollPosition(edge: .top) == ScrollPosition(edge: .bottom)])
    r.record("ids", [ScrollPosition(id: 5) == ScrollPosition(id: 5), ScrollPosition(id: 5) == ScrollPosition(id: 6),
                     ScrollPosition(id: 5) == ScrollPosition(id: 5, anchor: .top)])
    r.record("points", [ScrollPosition(point: CGPoint(x: 0, y: 50)) == ScrollPosition(point: CGPoint(x: 0, y: 50)),
                        ScrollPosition(point: CGPoint(x: 0, y: 50)) == ScrollPosition(x: 0, y: 50),
                        ScrollPosition(point: .zero) == ScrollPosition(edge: .top),
                        ScrollPosition(y: 50) == ScrollPosition(x: 0, y: 50)])
    r.record("scrolled", [scrolledTop == ScrollPosition(idType: Int.self, edge: .top),
                          scrolledPoint == ScrollPosition(idType: Int.self, point: CGPoint(x: 0, y: 50)),
                          scrolledID == ScrollPosition(id: 5), scrolledTop == typed, scrolledID == typed])
    r.record("again", [twice == scrolledTop, back == scrolledTop])
}
