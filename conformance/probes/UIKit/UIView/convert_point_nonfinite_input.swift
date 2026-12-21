// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_convert_point_nonfinite_input(_ r: Recorder) {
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
    let a = UIView(frame: CGRect(x: 20, y: 30, width: 70, height: 90))
    let b = UIView(frame: CGRect(x: 80, y: 50, width: 90, height: 60))
    a.bounds.origin = CGPoint(x: -8, y: 14)
    b.bounds.origin = CGPoint(x: 6, y: -3)
    parent.addSubview(a)
    parent.addSubview(b)
    let xValues: [CGFloat] = [17, .infinity, -.infinity, .nan]
    let yValues: [CGFloat] = [23, .infinity, -.infinity, .nan]
    let names = ["Finite", "PositiveInfinity", "NegativeInfinity", "NaN"]
    for (i, x) in xValues.enumerated() {
        for (j, y) in yValues.enumerated() {
            let point = CGPoint(x: x, y: y)
            let key = "x" + names[i] + "y" + names[j]
            recordPoint(key + "SiblingTo", a.convert(point, to: b))
            recordPoint(key + "SiblingFrom", b.convert(point, from: a))
            recordPoint(key + "ParentTo", a.convert(point, to: parent))
            recordPoint(key + "ParentFrom", parent.convert(point, from: a))
            recordPoint(key + "LayerSiblingTo", a.layer.convert(point, to: b.layer))
            recordPoint(key + "LayerSiblingFrom", b.layer.convert(point, from: a.layer))
            recordPoint(key + "LayerParentTo", a.layer.convert(point, to: parent.layer))
            recordPoint(key + "LayerParentFrom", parent.layer.convert(point, from: a.layer))
        }
    }
    withExtendedLifetime(parent) {}
}
