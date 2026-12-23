// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSTextTab_conformances(_ r: Recorder) {
    let _: NSTextTab.Type = NSTextTab.self
    func requireCVarArg<T: CVarArg>(_ type: T.Type) {}
    requireCVarArg(NSTextTab.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    requireCustomDebugStringConvertible(NSTextTab.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}
    requireCustomStringConvertible(NSTextTab.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSTextTab.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSTextTab.self)
    func requireNSCoding<T: NSCoding>(_ type: T.Type) {}
    requireNSCoding(NSTextTab.self)
    func requireNSCopying<T: NSCopying>(_ type: T.Type) {}
    requireNSCopying(NSTextTab.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}
    requireNSObjectProtocol(NSTextTab.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}
    requireNSSecureCoding(NSTextTab.self)
    r.record("compiled", true)
}
