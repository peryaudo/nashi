// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_mountedVolumeURLs_includingResourceValuesForKeys_options(_ r: Recorder) {
    let _: (FileManager) -> ([URLResourceKey]?, FileManager.VolumeEnumerationOptions) -> [URL]? = FileManager.mountedVolumeURLs(includingResourceValuesForKeys:options:)
    r.record("compiled", true)
}
