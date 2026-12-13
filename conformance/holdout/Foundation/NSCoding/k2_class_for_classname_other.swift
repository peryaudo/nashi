// SPDX-License-Identifier: Apache-2.0
// K2: as the public probe k2_class_for_classname_bare, with a name of another spelling and no dot.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k2_class_for_classname_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "k2o")))
    let ofClass: AnyClass? = NSKeyedUnarchiver.class(forClassName: "NoDotName")
    let ofInstance: AnyClass? = unarchiver.class(forClassName: "NoDotName")
    r.record("class_answer_nil", ofClass == nil)
    r.record("instance_answer_nil", ofInstance == nil)
}
