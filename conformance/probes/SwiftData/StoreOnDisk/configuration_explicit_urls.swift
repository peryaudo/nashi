// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_StoreOnDisk_configuration_explicit_urls(_ r: Recorder) {
    let directory = FileManager.default.temporaryDirectory
    for name in ["nashi_disk_explicit.data", "nashi_disk_explicit"] {
        let url = directory.appendingPathComponent(name)
        let config = ModelConfiguration(url: url)
        r.record(name + ".name", config.name)
        r.record(name + ".url", config.url == url)
        r.record(name + ".flags", [config.isStoredInMemoryOnly, config.allowsSave])
    }
}
