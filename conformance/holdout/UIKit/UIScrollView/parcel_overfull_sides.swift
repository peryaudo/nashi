// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_parcel_overfull_sides(_ r: Recorder) {
    let rect: CGRect = CGRect(x: 4, y: 8, width: 60, height: 50)
    let insets: UIEdgeInsets = UIEdgeInsets(top: 30, left: 35, bottom: 40, right: 45)
    let result = rect.inset(by: insets)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("components", components.map { String(Double($0).bitPattern, radix: 16) })
    r.record("classification", [result.isNull, result.isInfinite, result.isEmpty])
}
