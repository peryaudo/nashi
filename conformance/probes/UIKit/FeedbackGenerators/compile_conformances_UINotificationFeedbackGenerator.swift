// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_compile_conformances_UINotificationFeedbackGenerator(_ r: Recorder) {
    func require0<T: CVarArg>(_ type: T.Type) {}
    require0(UINotificationFeedbackGenerator.self)
    func require1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require1(UINotificationFeedbackGenerator.self)
    func require2<T: CustomStringConvertible>(_ type: T.Type) {}
    require2(UINotificationFeedbackGenerator.self)
    func require3<T: Equatable>(_ type: T.Type) {}
    require3(UINotificationFeedbackGenerator.self)
    func require4<T: Hashable>(_ type: T.Type) {}
    require4(UINotificationFeedbackGenerator.self)
    func require5<T: NSObjectProtocol>(_ type: T.Type) {}
    require5(UINotificationFeedbackGenerator.self)
    func require6<T: Sendable>(_ type: T.Type) {}
    require6(UINotificationFeedbackGenerator.self)
    func require7<T: UIInteraction>(_ type: T.Type) {}
    require7(UINotificationFeedbackGenerator.self)
    func require8<T: SendableMetatype>(_ type: T.Type) {}
    require8(UINotificationFeedbackGenerator.self)
    r.record("compiled", true)
}
