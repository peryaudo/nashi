// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_compile_conformances_UIFeedbackGenerator(_ r: Recorder) {
    func require0<T: CVarArg>(_ type: T.Type) {}
    require0(UIFeedbackGenerator.self)
    func require1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require1(UIFeedbackGenerator.self)
    func require2<T: CustomStringConvertible>(_ type: T.Type) {}
    require2(UIFeedbackGenerator.self)
    func require3<T: Equatable>(_ type: T.Type) {}
    require3(UIFeedbackGenerator.self)
    func require4<T: Hashable>(_ type: T.Type) {}
    require4(UIFeedbackGenerator.self)
    func require5<T: NSObjectProtocol>(_ type: T.Type) {}
    require5(UIFeedbackGenerator.self)
    func require6<T: Sendable>(_ type: T.Type) {}
    require6(UIFeedbackGenerator.self)
    func require7<T: UIInteraction>(_ type: T.Type) {}
    require7(UIFeedbackGenerator.self)
    func require8<T: Copyable>(_ type: T.Type) {}
    require8(UIFeedbackGenerator.self)
    func require9<T: Escapable>(_ type: T.Type) {}
    require9(UIFeedbackGenerator.self)
    r.record("compiled", true)
}
