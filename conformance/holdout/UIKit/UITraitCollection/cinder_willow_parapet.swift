// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_cinder_willow_parapet(_ r: Recorder) {
    r.record("values", [UIUserInterfaceSizeClass(rawValue: 1)?.rawValue ?? -999, UIUserInterfaceIdiom(rawValue: 5)?.rawValue ?? -999, UILegibilityWeight(rawValue: 1)?.rawValue ?? -999, UIDisplayGamut(rawValue: -1)?.rawValue ?? -999])
    r.record("missing", [UIUserInterfaceLevel(rawValue: 3) == nil, UIAccessibilityContrast(rawValue: 2) == nil, UITraitEnvironmentLayoutDirection(rawValue: -1) == nil, UIListEnvironment(rawValue: 8) == nil, UIForceTouchCapability(rawValue: 3) == nil])
}
