// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_semanticContentAttribute(_ r: Recorder) {
    let _: (UIView) -> UISemanticContentAttribute = { $0.semanticContentAttribute }
    let _: (UIView, UISemanticContentAttribute) -> Void = { $0.semanticContentAttribute = $1 }
    r.record("compiled", true)
}
