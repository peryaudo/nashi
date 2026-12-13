// SPDX-License-Identifier: Apache-2.0
// S5: class-side description() and debugDescription().
import Foundation
import ProbeKit

private final class S5Sub: NSObject {}

func probe_Foundation_NSObject_s5_class_description(_ r: Recorder) {
    r.record("nsobject_description", NSObject.description())
    r.record("nsobject_debug", NSObject.debugDescription())
    r.record("sub_description_is_class_name", S5Sub.description() == NSStringFromClass(S5Sub.self))
    r.record("sub_debug_is_description", S5Sub.debugDescription() == S5Sub.description())
}
