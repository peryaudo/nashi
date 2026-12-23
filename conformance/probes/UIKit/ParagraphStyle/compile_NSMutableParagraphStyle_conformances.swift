// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSMutableParagraphStyle_conformances(_ r: Recorder) {
    let _: NSMutableParagraphStyle.Type = NSMutableParagraphStyle.self
    let _: NSParagraphStyle.Type = NSMutableParagraphStyle.self
    func requireCVarArg<T: CVarArg>(_ type: T.Type) {}
    requireCVarArg(NSMutableParagraphStyle.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    requireCustomDebugStringConvertible(NSMutableParagraphStyle.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}
    requireCustomStringConvertible(NSMutableParagraphStyle.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSMutableParagraphStyle.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSMutableParagraphStyle.self)
    func requireNSCoding<T: NSCoding>(_ type: T.Type) {}
    requireNSCoding(NSMutableParagraphStyle.self)
    func requireNSCopying<T: NSCopying>(_ type: T.Type) {}
    requireNSCopying(NSMutableParagraphStyle.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}
    requireNSObjectProtocol(NSMutableParagraphStyle.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}
    requireNSSecureCoding(NSMutableParagraphStyle.self)
    func requireNSMutableCopying<T: NSMutableCopying>(_ type: T.Type) {}
    requireNSMutableCopying(NSMutableParagraphStyle.self)
    r.record("compiled", true)
}
