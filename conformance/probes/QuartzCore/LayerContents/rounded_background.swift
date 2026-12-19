// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_rounded_background(_ r: Recorder) {
    let size = CGSize(width: 176, height: 112)
    let host = UIView(frame: CGRect(origin: .zero, size: size))
    let layer = CALayer()
    layer.frame = CGRect(x: 40, y: 16, width: 96, height: 80)
    layer.contentsScale = 1
    layer.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    host.layer.addSublayer(layer)
    layer.cornerRadius = 24
    layer.masksToBounds = false
    r.samples("rgba", host, size: size, points: [CGPoint(x: 44.5, y: 20.5), CGPoint(x: 52.5, y: 28.5), CGPoint(x: 64.5, y: 40.5), CGPoint(x: 88.5, y: 56.5)])
}
