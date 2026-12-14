// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_FileManager_attributes_item_type_casts(_ r: Recorder) {
    do {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("nashi_FM_attributes_item_type_casts")
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }

        let file = root.appendingPathComponent("file")
        try Data([1]).write(to: file)
        let directory = root.appendingPathComponent("directory")
        try fm.createDirectory(at: directory, withIntermediateDirectories: false)
        let link = root.appendingPathComponent("link")
        try fm.createSymbolicLink(atPath: link.path, withDestinationPath: "file")

        for item in [file, directory, link] {
            let type = try fm.attributesOfItem(atPath: item.path)[.type]
            r.record(item.lastPathComponent + ".typed", (type as? FileAttributeType)?.rawValue)
            r.record(item.lastPathComponent + ".string", type as? String)
        }
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
