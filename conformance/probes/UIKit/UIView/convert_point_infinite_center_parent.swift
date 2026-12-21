// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_convert_point_infinite_center_parent(_ r: Recorder) {
    func recordPoint(_ key: String, _ point: CGPoint) {
        let components = [point.x, point.y]
        r.record(key + "Classes", components.map { value in
            if value.isNaN { return "nan" }
            if value.isInfinite { return value.sign == .minus ? "negativeInfinity" : "positiveInfinity" }
            return "finite"
        })
        r.record(key + "FiniteValues", components.filter { $0.isFinite }.map { Double($0) })
    }

    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 240))
    let child = UIView(frame: CGRect(x: 80, y: 50, width: 90, height: 60))
    child.bounds.origin = CGPoint(x: 6, y: -3)
    parent.addSubview(child)
    let point = CGPoint(x: 17, y: 23)
    let centers: [(String, CGPoint)] = [
        ("positiveX", CGPoint(x: CGFloat.infinity, y: 41)),
        ("negativeX", CGPoint(x: -CGFloat.infinity, y: 41)),
        ("positiveY", CGPoint(x: 53, y: CGFloat.infinity)),
        ("negativeY", CGPoint(x: 53, y: -CGFloat.infinity))
    ]
    for (key, center) in centers {
        child.center = center
        recordPoint(key + "Center", child.center)
        recordPoint(key + "OutTo", child.convert(point, to: parent))
        recordPoint(key + "OutFrom", parent.convert(point, from: child))
        recordPoint(key + "IntoTo", parent.convert(point, to: child))
        recordPoint(key + "IntoFrom", child.convert(point, from: parent))
        recordPoint(key + "LayerOutTo", child.layer.convert(point, to: parent.layer))
        recordPoint(key + "LayerOutFrom", parent.layer.convert(point, from: child.layer))
        recordPoint(key + "LayerIntoTo", parent.layer.convert(point, to: child.layer))
        recordPoint(key + "LayerIntoFrom", child.layer.convert(point, from: parent.layer))
    }
    withExtendedLifetime(parent) {}
}
