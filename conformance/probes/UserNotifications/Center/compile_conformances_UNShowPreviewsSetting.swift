// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNShowPreviewsSetting(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNShowPreviewsSetting.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNShowPreviewsSetting.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNShowPreviewsSetting.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNShowPreviewsSetting.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNShowPreviewsSetting.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNShowPreviewsSetting.self)
    r.record("compiles", true)
}
