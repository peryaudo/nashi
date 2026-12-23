// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitCollection_coding(_ r: Recorder) {
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UITraitCollection.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UITraitCollection.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UITraitCollection.self)
    let _: (NSCoder) -> UITraitCollection? = { UITraitCollection(coder: $0) }
    r.record("compiled", true)
}
