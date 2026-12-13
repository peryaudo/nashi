// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_FileManagerDelegate(_ r: Recorder) {
    final class Probe: NSObject, FileManagerDelegate {}
    let d: any FileManagerDelegate & NSObjectProtocol = Probe()
    _ = d
    r.record("conforms", true)
}
