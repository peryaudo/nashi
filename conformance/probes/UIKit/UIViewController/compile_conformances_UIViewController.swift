// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_conformances_UIViewController(_ r: Recorder) {
    func require0<T: NSCoding>(_ type: T.Type) {}
    require0(UIViewController.self)
    func require2<T: CVarArg>(_ type: T.Type) {}
    require2(UIViewController.self)
    func require3<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require3(UIViewController.self)
    func require4<T: CustomStringConvertible>(_ type: T.Type) {}
    require4(UIViewController.self)
    func require5<T: Equatable>(_ type: T.Type) {}
    require5(UIViewController.self)
    func require6<T: Hashable>(_ type: T.Type) {}
    require6(UIViewController.self)
    func require7<T: NSObjectProtocol>(_ type: T.Type) {}
    require7(UIViewController.self)
    func require8<T: Sendable>(_ type: T.Type) {}
    require8(UIViewController.self)
    func require9<T: SendableMetatype>(_ type: T.Type) {}
    require9(UIViewController.self)
    r.record("compiled", true)
}
