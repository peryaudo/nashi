// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_screen_metrics(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let screen = UIScreen.main
    r.record("bounds", rectValues(screen.bounds), as: .geometry)
    r.record("scale", Double(screen.scale))
    r.record("nativeBounds", rectValues(screen.nativeBounds), as: .geometry)
    r.record("nativeScale", Double(screen.nativeScale))
    r.record("pixelSizeMatches", screen.nativeBounds.size == CGSize(width: screen.bounds.width * screen.scale, height: screen.bounds.height * screen.scale))
    r.record("scaleMatches", screen.scale == screen.nativeScale)
}
