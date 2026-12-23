// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_conformances_UITraitCollection(_ r: Recorder) {
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UITraitCollection.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UITraitCollection.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UITraitCollection.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UITraitCollection.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UITraitCollection.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UITraitCollection.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UITraitCollection.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UITraitCollection.self)
    r.record("compiled", true)
}
