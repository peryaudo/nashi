// SPDX-License-Identifier: Apache-2.0
// U45: the documented iOS raw-value mapping.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_VolumeEnumerationOptions_raw_values(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        let values: [(String, FileManager.VolumeEnumerationOptions)] = [
            ("skipHiddenVolumes", .skipHiddenVolumes),
            ("produceFileReferenceURLs", .produceFileReferenceURLs),
        ]
        for (name, value) in values {
            r.record(name, value.rawValue)
        }
    }
}
