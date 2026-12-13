// SPDX-License-Identifier: Apache-2.0
// S5: as s5_class_description, with Foundation classes.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_s5_class_description_other(_ r: Recorder) {
    r.record("nsstring", NSString.description())
    r.record("nsnumber_debug", NSNumber.debugDescription())
    r.record("nsstring_is_class_name", NSString.description() == NSStringFromClass(NSString.self))
}
