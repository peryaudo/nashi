// SPDX-License-Identifier: Apache-2.0
// R9: as r9_class_names, with other classes.
import Foundation
import ProbeKit

@objc(NamedSubR9Other) final class NamedOtherR9: NSObject {}
final class R9OtherSub: NSObject {}

func probe_Foundation_NSObject_r9_class_names_other(_ r: Recorder) {
    r.record("named", NSStringFromClass(NamedOtherR9.self))
    r.record("sub_is_reflecting", NSStringFromClass(R9OtherSub.self) == String(reflecting: R9OtherSub.self))
    r.record("nsnumber", NSStringFromClass(NSNumber.self))
    r.record("nsdata", NSStringFromClass(NSData.self))
    r.record("nserror", NSStringFromClass(NSError.self))
}
