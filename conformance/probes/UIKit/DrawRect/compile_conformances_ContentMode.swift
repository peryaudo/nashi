// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_conformances_ContentMode(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) {}
    need(UIView.ContentMode.self)
    r.record("compiled", true)
}
