// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_NSCoder_uiEdgeInsets_for(_ r: Recorder) {
    let _: (String) -> UIEdgeInsets = NSCoder.uiEdgeInsets(for:)
    r.record("compiled", true)
}
