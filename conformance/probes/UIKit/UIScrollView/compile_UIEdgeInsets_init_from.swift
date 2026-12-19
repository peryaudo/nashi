// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_init_from(_ r: Recorder) {
    let _: (any Decoder) throws -> UIEdgeInsets = { try UIEdgeInsets(from: $0) }
    r.record("compiled", true)
}
