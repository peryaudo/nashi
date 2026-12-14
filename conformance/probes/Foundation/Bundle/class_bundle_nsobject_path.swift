// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_class_bundle_nsobject_path(_ r: Recorder) {
    let objectBundle = Bundle(for: NSObject.self)
    let stringBundle = Bundle(for: NSString.self)
    r.record("samePath", objectBundle.bundlePath == stringBundle.bundlePath)
    r.record("objectInsideStringBundle", objectBundle.bundlePath.hasPrefix(stringBundle.bundlePath + "/"))
    r.record("stringInsideObjectBundle", stringBundle.bundlePath.hasPrefix(objectBundle.bundlePath + "/"))
}
