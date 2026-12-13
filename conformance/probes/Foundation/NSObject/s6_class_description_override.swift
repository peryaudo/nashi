// SPDX-License-Identifier: Apache-2.0
// S6: a subclass overriding only the class method description(); does debugDescription() follow it?
import Foundation
import ProbeKit

private final class S6Sub: NSObject {
    override class func description() -> String { "S6-custom-class-text" }
}

func probe_Foundation_NSObject_s6_class_description_override(_ r: Recorder) {
    r.record("description", S6Sub.description())
    r.record("debug_follows_override", S6Sub.debugDescription() == "S6-custom-class-text")
    r.record("debug", S6Sub.debugDescription())
}
