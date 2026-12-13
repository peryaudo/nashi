// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_URLResourceKey_bridge(_ r: Recorder) {
    let string: NSString = URLResourceKey.isPackageKey as NSString
    let array: NSArray = [URLResourceKey.isPackageKey] as NSArray
    _ = string
    _ = array
    r.record("compiled", true)
}
