// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_hollow_orchard_turning(_ r: Recorder) {
    let image = UIImage(systemName: "globe")!
    r.record("values", [image.renderingMode.rawValue, image.imageOrientation.rawValue, image.flipsForRightToLeftLayoutDirection ? 1 : 0])
}
