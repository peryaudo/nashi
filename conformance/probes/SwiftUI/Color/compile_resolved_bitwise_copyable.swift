// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_resolved_bitwise_copyable(_ r: Recorder) {
    func need<T: BitwiseCopyable>(_: T.Type) {}
    need(Color.Resolved.self)
    r.record("compiles", true)
}
