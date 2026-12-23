// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Performer: NSObject, CAAction {
    func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?) {}
}

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAAction(_ r: Recorder) {
    let action: any CAAction = Performer()
    let _: (String, Any, [AnyHashable: Any]?) -> Void = {
        action.run(forKey: $0, object: $1, arguments: $2)
    }
    r.record("compiled", true)
}
