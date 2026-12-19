// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_mixed_sublayers_exchange_0_1(_ r: Recorder) {
    let v = UIView()
    let children = (0..<4).map { i -> UIView in
        let child = UIView()
        child.tag = i + 1
        return child
    }
    for child in children { v.addSubview(child) }
    v.layer.insertSublayer(CALayer(), at: 1)
    v.exchangeSubview(at: 0, withSubviewAt: 1)
    r.record("views", v.subviews.map { $0.tag })
    r.record("layers", v.layer.sublayers?.map { layer in
        children.first { $0.layer === layer }?.tag ?? -1
    })
}
