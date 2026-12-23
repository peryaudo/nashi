// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_compile_conformances_UISelectionFeedbackGenerator(_ r: Recorder) {
    func require0<T: CVarArg>(_ type: T.Type) {}
    require0(UISelectionFeedbackGenerator.self)
    func require1<T: CustomDebugStringConvertible>(_ type: T.Type) {}
    require1(UISelectionFeedbackGenerator.self)
    func require2<T: CustomStringConvertible>(_ type: T.Type) {}
    require2(UISelectionFeedbackGenerator.self)
    func require3<T: Equatable>(_ type: T.Type) {}
    require3(UISelectionFeedbackGenerator.self)
    func require4<T: Hashable>(_ type: T.Type) {}
    require4(UISelectionFeedbackGenerator.self)
    func require5<T: NSObjectProtocol>(_ type: T.Type) {}
    require5(UISelectionFeedbackGenerator.self)
    func require6<T: Sendable>(_ type: T.Type) {}
    require6(UISelectionFeedbackGenerator.self)
    func require7<T: UIInteraction>(_ type: T.Type) {}
    require7(UISelectionFeedbackGenerator.self)
    func require8<T: SendableMetatype>(_ type: T.Type) {}
    require8(UISelectionFeedbackGenerator.self)
    r.record("compiled", true)
}
