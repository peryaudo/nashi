// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_NSFileManagerResumeSyncBehavior_init_rawValue(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (Int) -> NSFileManagerResumeSyncBehavior? = NSFileManagerResumeSyncBehavior.init(rawValue:)
        r.record("compiled", true)
    }
}
