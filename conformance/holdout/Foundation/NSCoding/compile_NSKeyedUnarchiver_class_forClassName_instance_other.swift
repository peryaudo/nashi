// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.class(forClassName:), in another form than the public probe compile_NSKeyedUnarchiver_class_forClassName_instance.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_class_forClassName_instance_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (String) -> AnyClass? = unarchiver.`class`(forClassName:)
    _ = f
    r.record("compiled", true)
}
