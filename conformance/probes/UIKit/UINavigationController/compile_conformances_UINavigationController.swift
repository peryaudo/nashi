// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_conformances_UINavigationController(_ r: Recorder) {
    func require0<T: CVarArg>(_ type: T.Type) {}
    require0(UINavigationController.self)
    func require1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require1(UINavigationController.self)
    func require2<T: CustomStringConvertible>(_ type: T.Type) {}
    require2(UINavigationController.self)
    func require3<T: Equatable>(_ type: T.Type) {}
    require3(UINavigationController.self)
    func require4<T: Hashable>(_ type: T.Type) {}
    require4(UINavigationController.self)
    func require5<T: NSCoding>(_ type: T.Type) {}
    require5(UINavigationController.self)
    func require6<T: NSExtensionRequestHandling>(_ type: T.Type) {}
    require6(UINavigationController.self)
    func require7<T: NSObjectProtocol>(_ type: T.Type) {}
    require7(UINavigationController.self)
    func require8<T: Sendable>(_ type: T.Type) {}
    require8(UINavigationController.self)
    func require9<T: SendableMetatype>(_ type: T.Type) {}
    require9(UINavigationController.self)
    r.record("compiled", true)
}
