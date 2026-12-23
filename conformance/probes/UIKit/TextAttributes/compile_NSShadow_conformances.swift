// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSShadow_conformances(_ r: Recorder) {
    func requireCVarArg<T: CVarArg>(_ type: T.Type) {}
    requireCVarArg(NSShadow.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    requireCustomDebugStringConvertible(NSShadow.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}
    requireCustomStringConvertible(NSShadow.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSShadow.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSShadow.self)
    func requireNSCoding<T: NSCoding>(_ type: T.Type) {}
    requireNSCoding(NSShadow.self)
    func requireNSCopying<T: NSCopying>(_ type: T.Type) {}
    requireNSCopying(NSShadow.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}
    requireNSObjectProtocol(NSShadow.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}
    requireNSSecureCoding(NSShadow.self)
    r.record("compiled", true)
}
