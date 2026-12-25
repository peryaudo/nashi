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
func probe_SwiftUI_ScrollPosition_position_values_without_view(_ r: Recorder) {
    do {
        let made: [(String, ScrollPosition)] = [
            ("never", ScrollPosition()),
            ("typed", ScrollPosition(idType: Int.self)),
            ("top", ScrollPosition(idType: Int.self, edge: .top)),
            ("trailing", ScrollPosition(edge: .trailing)),
            ("point", ScrollPosition(idType: Int.self, point: CGPoint(x: 12, y: 340))),
            ("zeroPoint", ScrollPosition(point: .zero)),
            ("x", ScrollPosition(idType: Int.self, x: 25)),
            ("y", ScrollPosition(idType: Int.self, y: -40)),
            ("xy", ScrollPosition(idType: Int.self, x: 15, y: 90)),
            ("id", ScrollPosition(id: 7)),
            ("idBottom", ScrollPosition(id: 9, anchor: .bottom)),
        ]
        for (name, position) in made {
            r.record(name, describe(position))
        }
    }
    do {
        var position = ScrollPosition(idType: Int.self)
        position.scrollTo(edge: .bottom)
        r.record("writtenBottom", describe(position))
        position.scrollTo(point: CGPoint(x: 4, y: 80))
        r.record("writtenPoint", describe(position))
        position.scrollTo(id: 11, anchor: .center)
        r.record("writtenId", describe(position))
        position.scrollTo(x: 33)
        r.record("writtenX", describe(position))
        position.scrollTo(x: 21, y: 66)
        r.record("writtenXy", describe(position))
        position.isPositionedByUser = false
        r.record("writtenXyNotByUser", describe(position))
        position.isPositionedByUser = true
        r.record("writtenXyByUser", describe(position))
        position.scrollTo(edge: .leading)
        r.record("writtenLeadingAfterUser", describe(position))
        position.isPositionedByUser = true
        r.record("writtenLeadingByUser", describe(position))
        position.scrollTo(id: 3)
        position.isPositionedByUser = true
        r.record("writtenIdByUser", describe(position))
    }
}
