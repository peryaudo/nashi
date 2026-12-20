// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_TraitStyleInventory_compile_conformances_UIUserInterfaceStyle(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UIUserInterfaceStyle.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UIUserInterfaceStyle.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UIUserInterfaceStyle.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UIUserInterfaceStyle.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UIUserInterfaceStyle.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UIUserInterfaceStyle.self)
    r.record("compiled", true)
}
