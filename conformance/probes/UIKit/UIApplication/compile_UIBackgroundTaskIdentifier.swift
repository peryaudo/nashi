// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIBackgroundTaskIdentifier(_ r: Recorder) {
    func requireValue<T: BitwiseCopyable & Equatable & Hashable & Sendable & SendableMetatype>(_ type: T.Type) {}
    func requireRaw<T: RawRepresentable>(_ type: T.Type) {}
    requireValue(UIBackgroundTaskIdentifier.self)
    requireRaw(UIBackgroundTaskIdentifier.self)
    let _: UIBackgroundTaskIdentifier = .invalid
    let _: (Int) -> UIBackgroundTaskIdentifier = { UIBackgroundTaskIdentifier(rawValue: $0) }
    let _: (UIBackgroundTaskIdentifier) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
