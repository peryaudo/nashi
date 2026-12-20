// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_conformances_UINotificationFeedbackGenerator_FeedbackType(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(UINotificationFeedbackGenerator.FeedbackType.self)
    r.record("compiles", true)
}
