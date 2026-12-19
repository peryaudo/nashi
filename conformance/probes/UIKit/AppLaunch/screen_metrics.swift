// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_screen_metrics(_ r: Recorder) {
    let screen = UIScreen.main
    r.record("bounds", screen.bounds, as: .geometry)
    r.record("scale", screen.scale)
    r.record("nativeBounds", screen.nativeBounds, as: .geometry)
    r.record("nativeScale", screen.nativeScale)
    r.record("pixelSizeMatches", screen.nativeBounds.size == CGSize(width: screen.bounds.width * screen.scale, height: screen.bounds.height * screen.scale))
    r.record("scaleMatches", screen.scale == screen.nativeScale)
}
