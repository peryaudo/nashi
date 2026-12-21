// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_convert_rank_one_affine(_ r: Recorder) {
    func recordComponents(_ key: String, _ components: [CGFloat]) {
        r.record(key + "Classes", components.map { value in
            if value.isNaN { return "nan" }
            if value.isInfinite { return value.sign == .minus ? "negativeInfinity" : "positiveInfinity" }
            return "finite"
        })
        r.record(key + "FiniteValues", components.filter { $0.isFinite }.map { Double($0) })
    }
    func recordPoint(_ key: String, _ point: CGPoint) {
        recordComponents(key, [point.x, point.y])
    }
    func recordRect(_ key: String, _ rect: CGRect) {
        recordComponents(key, [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
    }

    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 240))
    let a = UIView(frame: CGRect(x: 20, y: 30, width: 70, height: 90))
    let b = UIView(frame: CGRect(x: 80, y: 50, width: 90, height: 60))
    a.bounds.origin = CGPoint(x: -8, y: 14)
    b.bounds.origin = CGPoint(x: 6, y: -3)
    parent.addSubview(a)
    parent.addSubview(b)
    b.transform = CGAffineTransform(a: 0, b: 0, c: 0, d: 2, tx: 11, ty: -7)
    let point = CGPoint(x: 17, y: 23)
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)

    recordPoint("pointIntoTo", a.convert(point, to: b))
    recordPoint("pointIntoFrom", b.convert(point, from: a))
    recordPoint("pointOutTo", b.convert(point, to: a))
    recordPoint("pointOutFrom", a.convert(point, from: b))
    recordRect("rectIntoTo", a.convert(rect, to: b))
    recordRect("rectIntoFrom", b.convert(rect, from: a))
    recordRect("rectOutTo", b.convert(rect, to: a))
    recordRect("rectOutFrom", a.convert(rect, from: b))

    recordPoint("layerPointIntoTo", a.layer.convert(point, to: b.layer))
    recordPoint("layerPointIntoFrom", b.layer.convert(point, from: a.layer))
    recordPoint("layerPointOutTo", b.layer.convert(point, to: a.layer))
    recordPoint("layerPointOutFrom", a.layer.convert(point, from: b.layer))
    recordRect("layerRectIntoTo", a.layer.convert(rect, to: b.layer))
    recordRect("layerRectIntoFrom", b.layer.convert(rect, from: a.layer))
    recordRect("layerRectOutTo", b.layer.convert(rect, to: a.layer))
    recordRect("layerRectOutFrom", a.layer.convert(rect, from: b.layer))
    withExtendedLifetime(parent) {}
}
