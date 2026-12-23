// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UIImage_Configuration_members(_ r: Recorder) {
    let _: (UIImage.Configuration) -> UITraitCollection? = { $0.traitCollection }
    let _: (UIImage.Configuration) -> Locale? = { $0.locale }
    let _: (UIImage.Configuration, UIImage.Configuration?) -> UIImage.Configuration = { $0.applying($1) }
    let _: (UIImage.Configuration, UITraitCollection?) -> UIImage.Configuration = { $0.withTraitCollection($1) }
    let _: (UIImage.Configuration, Locale?) -> UIImage.Configuration = { $0.withLocale($1) }
    let _: (UITraitCollection?) -> UIImage.Configuration = { UIImage.Configuration(traitCollection: $0) }
    let _: (Locale?) -> UIImage.Configuration = { UIImage.Configuration(locale: $0) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UIImage.Configuration.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UIImage.Configuration.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UIImage.Configuration.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UIImage.Configuration.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UIImage.Configuration.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UIImage.Configuration.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UIImage.Configuration.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UIImage.Configuration.self)
    r.record("compiled", true)
}
