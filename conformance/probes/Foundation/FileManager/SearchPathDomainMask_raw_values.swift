// SPDX-License-Identifier: Apache-2.0
// U45: the documented iOS raw-value mapping.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_SearchPathDomainMask_raw_values(_ r: Recorder) {
    let values: [(String, FileManager.SearchPathDomainMask)] = [
        ("userDomainMask", .userDomainMask),
        ("localDomainMask", .localDomainMask),
        ("networkDomainMask", .networkDomainMask),
        ("systemDomainMask", .systemDomainMask),
        ("allDomainsMask", .allDomainsMask),
    ]
    for (name, value) in values {
        r.record(name, value.rawValue)
    }
}
