// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_conformances_UINavigationBar(_ r: Recorder) {
    func require0<T: CVarArg>(_ type: T.Type) {}
    require0(UINavigationBar.self)
    func require1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require1(UINavigationBar.self)
    func require2<T: CustomStringConvertible>(_ type: T.Type) {}
    require2(UINavigationBar.self)
    func require3<T: Equatable>(_ type: T.Type) {}
    require3(UINavigationBar.self)
    func require4<T: Hashable>(_ type: T.Type) {}
    require4(UINavigationBar.self)
    func require5<T: NSCoding>(_ type: T.Type) {}
    require5(UINavigationBar.self)
    func require6<T: NSObjectProtocol>(_ type: T.Type) {}
    require6(UINavigationBar.self)
    func require7<T: Sendable>(_ type: T.Type) {}
    require7(UINavigationBar.self)
    func require8<T: SendableMetatype>(_ type: T.Type) {}
    require8(UINavigationBar.self)
    r.record("compiled", true)
}
