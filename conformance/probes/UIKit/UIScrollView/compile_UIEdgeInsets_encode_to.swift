// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_encode_to(_ r: Recorder) {
    let _: (UIEdgeInsets, any Encoder) throws -> Void = { try $0.encode(to: $1) }
    r.record("compiled", true)
}
