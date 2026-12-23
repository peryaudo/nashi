// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSParagraphStyle_conformances(_ r: Recorder) {
    let _: NSParagraphStyle.Type = NSParagraphStyle.self
    func requireCVarArg<T: CVarArg>(_ type: T.Type) {}
    requireCVarArg(NSParagraphStyle.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    requireCustomDebugStringConvertible(NSParagraphStyle.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}
    requireCustomStringConvertible(NSParagraphStyle.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSParagraphStyle.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSParagraphStyle.self)
    func requireNSCoding<T: NSCoding>(_ type: T.Type) {}
    requireNSCoding(NSParagraphStyle.self)
    func requireNSCopying<T: NSCopying>(_ type: T.Type) {}
    requireNSCopying(NSParagraphStyle.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}
    requireNSObjectProtocol(NSParagraphStyle.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}
    requireNSSecureCoding(NSParagraphStyle.self)
    func requireNSMutableCopying<T: NSMutableCopying>(_ type: T.Type) {}
    requireNSMutableCopying(NSParagraphStyle.self)
    r.record("compiled", true)
}
