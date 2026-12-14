// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_FileManager_enumerator_path_type_casts(_ r: Recorder) {
    do {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("nashi_FM_enumerator_path_type_casts")
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }

        try Data([1]).write(to: root.appendingPathComponent("file"))
        try fm.createDirectory(at: root.appendingPathComponent("directory"), withIntermediateDirectories: false)
        try fm.createSymbolicLink(atPath: root.appendingPathComponent("link").path, withDestinationPath: "file")

        func recordCasts(_ key: String, _ type: Any?) {
            r.record(key + ".typed", (type as? FileAttributeType)?.rawValue)
            r.record(key + ".string", type as? String)
        }

        guard let enumerator = fm.enumerator(atPath: root.path) else {
            r.record("enumeratorMissing", true)
            return
        }
        recordCasts("root.directoryAttributes", enumerator.directoryAttributes?[.type])
        var fileTypes: [String: Any] = [:]
        var directoryTypes: [String: Any] = [:]
        var names: [String] = []
        while let name = enumerator.nextObject() as? String {
            names.append(name)
            fileTypes[name] = enumerator.fileAttributes?[.type]
            directoryTypes[name] = enumerator.directoryAttributes?[.type]
        }
        for name in names.sorted() {
            recordCasts(name + ".fileAttributes", fileTypes[name])
            recordCasts(name + ".directoryAttributes", directoryTypes[name])
        }
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
