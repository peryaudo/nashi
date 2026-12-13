// SPDX-License-Identifier: Apache-2.0
// U41: the inode change time across an attribute read of a write-only (0o200) file with a set creation date.
import Foundation
import ProbeKit
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

private func changeTime(_ path: String) -> [Int]? {
    var info = stat()
    guard stat(path, &info) == 0 else { return nil }
    #if canImport(Darwin)
    let time = info.st_ctimespec
    #else
    let time = info.st_ctim
    #endif
    return [Int(time.tv_sec), Int(time.tv_nsec)]
}

// Lets the file system clock move on, so that a later change gets a different time.
private func advance() {
    let timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: false) { _ in }
    while timer.isValid { _ = RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01)) }
}

func probe_Foundation_FileManager_setAttributes_creation_date_read_change_time_write_only(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_setAttributes_creation_date_read_change_time_write_only"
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
    let before = changeTime(file)
    r.record("statBefore", before != nil)
    advance()
    let attributes = try? fm.attributesOfItem(atPath: file)
    r.record("read", attributes != nil)
    r.record("creationDate", (attributes?[.creationDate] as? Date).map { Int($0.timeIntervalSince1970.rounded()) })
    let after = changeTime(file)
    r.record("statAfter", after != nil)
    r.record("changeTimeKept", before != nil && before == after)
    // Control: a mode change after the same wait is seen by this comparison.
    advance()
    try? fm.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file)
    let control = changeTime(file)
    r.record("controlSeen", control != nil && control != after)
}
