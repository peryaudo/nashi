// SPDX-License-Identifier: Apache-2.0
// K2: class(forClassName:) of NSKeyedUnarchiver, class and instance, called with the name in
// backquotes.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k2_class_for_classname_backquoted(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "k2")))
    let ofClass: AnyClass? = NSKeyedUnarchiver.`class`(forClassName: "probe.K2.quoted.none")
    let ofInstance: AnyClass? = unarchiver.`class`(forClassName: "probe.K2.quoted.none")
    r.record("class_answer_nil", ofClass == nil)
    r.record("instance_answer_nil", ofInstance == nil)
}
