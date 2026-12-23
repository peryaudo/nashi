// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSTextAttachment_conformances(_ r: Recorder) {
    func requireCVarArg<T: CVarArg>(_ type: T.Type) {}
    requireCVarArg(NSTextAttachment.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    requireCustomDebugStringConvertible(NSTextAttachment.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}
    requireCustomStringConvertible(NSTextAttachment.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSTextAttachment.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSTextAttachment.self)
    func requireNSCoding<T: NSCoding>(_ type: T.Type) {}
    requireNSCoding(NSTextAttachment.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}
    requireNSObjectProtocol(NSTextAttachment.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}
    requireNSSecureCoding(NSTextAttachment.self)
    r.record("compiled", true)
}
