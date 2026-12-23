// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private final class HandWrittenInteraction: NSObject, UIInteraction {
    weak var view: UIView?
    func willMove(to view: UIView?) {}
    func didMove(to view: UIView?) { self.view = view }
}

@MainActor
func probe_UIKit_FeedbackGenerators_compile_UIInteraction(_ r: Recorder) {
    let _: (any UIInteraction) -> any NSObjectProtocol = { $0 }
    let _: (any UIInteraction) -> UIView? = { $0.view }
    let _: (any UIInteraction, UIView?) -> Void = { $0.willMove(to: $1) }
    let _: (any UIInteraction, UIView?) -> Void = { $0.didMove(to: $1) }
    let _: () -> any UIInteraction = { HandWrittenInteraction() }
    r.record("compiled", true)
}
