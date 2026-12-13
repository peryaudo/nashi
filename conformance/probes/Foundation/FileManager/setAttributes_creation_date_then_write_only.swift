// SPDX-License-Identifier: Apache-2.0
// U40: a creation date set on a writable file, read back after the write-only mode 0o200 is applied.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_setAttributes_creation_date_then_write_only(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_setAttributes_creation_date_then_write_only"
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    defer { try? fm.removeItem(atPath: base) }
    let file = base + "/f.txt"
    r.record("created", fm.createFile(atPath: file, contents: Data("x".utf8), attributes: [.posixPermissions: 0o644]))
    var dateWritten = true
    do { try fm.setAttributes([.creationDate: Date(timeIntervalSince1970: 1_000_000_000)], ofItemAtPath: file) } catch { dateWritten = false }
    r.record("dateWritten", dateWritten)
    var modeChanged = true
    do { try fm.setAttributes([.posixPermissions: 0o200], ofItemAtPath: file) } catch { modeChanged = false }
    r.record("modeChanged", modeChanged)
    do {
        let attributes = try fm.attributesOfItem(atPath: file)
        r.record("read", true)
        r.record("creationDate", (attributes[.creationDate] as? Date).map { Int($0.timeIntervalSince1970.rounded()) })
        let bits = attributes[.posixPermissions]
        r.record("mode", (bits as? Int) ?? (bits as? UInt64).map { Int($0) } ?? (bits as? UInt).map { Int($0) })
    } catch {
        let ns = error as NSError
        r.record("read", false)
        r.record("domain", ns.domain)
        r.record("code", ns.code)
    }
}
