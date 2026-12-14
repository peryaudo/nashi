// SPDX-License-Identifier: Apache-2.0
// F6: NSMutableDictionary(contentsOfFile:) of a path where no file is, in a directory that is not there either: nil or not.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_f6_mutable_contentsOfFile_missing_other(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("Foundation_NSDictionary_f6_absent_dir").appendingPathComponent("none.plist")
    r.record("is_nil", NSMutableDictionary(contentsOfFile: url.path) == nil)
}
