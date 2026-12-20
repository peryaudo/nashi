// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_NSCoder_string_for_UIEdgeInsets(_ r: Recorder) {
    let _: (UIEdgeInsets) -> String = NSCoder.string(for:)
    r.record("compiled", true)
}
