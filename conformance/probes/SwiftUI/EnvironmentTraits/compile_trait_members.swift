// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_EnvironmentTraits_compile_trait_members(_ r: Recorder) {
    let contentSizes = { Array(ContentSizeCategory.allCases) }
    let schemes = { Array(ColorScheme.allCases) }
    let directions = { Array(LayoutDirection.allCases) }
    let modified = { (scheme: ColorScheme, radius: CGFloat, opaque: Bool) in
        Color.red.colorScheme(scheme).blur(radius: radius, opaque: opaque)
    }
    let defaultOpacity = { (radius: CGFloat) in Color.red.blur(radius: radius) }
    _ = (contentSizes, schemes, directions, modified, defaultOpacity)
    r.record("compiles", true)
}
