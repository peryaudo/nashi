// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_StoreOnDisk_configuration_equality(_ r: Recorder) {
    let directory = FileManager.default.temporaryDirectory
    let a = directory.appendingPathComponent("nashi_disk_equality_a")
    let b = directory.appendingPathComponent("nashi_disk_equality_b")
    let pairs = [
        (ModelConfiguration("a"), ModelConfiguration("a")),
        (ModelConfiguration("a"), ModelConfiguration("b")),
        (ModelConfiguration("a", url: a), ModelConfiguration("a", url: b)),
        (ModelConfiguration("a", url: a), ModelConfiguration("b", url: a)),
        (ModelConfiguration("a"), ModelConfiguration("a", isStoredInMemoryOnly: true))
    ]
    r.record("equal", pairs.map { $0.0 == $0.1 })
    r.record("hashAgrees", pairs.map { $0.0 != $0.1 || $0.0.hashValue == $0.1.hashValue })
}
