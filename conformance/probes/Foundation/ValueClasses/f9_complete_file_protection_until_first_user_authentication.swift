// SPDX-License-Identifier: Apache-2.0
// F9: write(toFile:options: .completeFileProtectionUntilFirstUserAuthentication) onto a missing file: thrown or not, the bytes read back.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

/// A directory of this probe under NSTemporaryDirectory(), removed first if it is there.
private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

/// The sorted names in a directory.
private func listing(_ dir: String) -> [String] {
    ((try? FileManager.default.contentsOfDirectory(atPath: dir)) ?? []).sorted()
}

/// A path inside a directory.
private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

/// Records the domain and code of an error and of its underlying error, under a prefix.
private func recordError(_ r: Recorder, _ prefix: String, _ error: Error?) {
    guard let error else {
        r.record(prefix + "thrown", false)
        return
    }
    let e = error as NSError
    r.record(prefix + "thrown", true)
    r.record(prefix + "domain", e.domain)
    r.record(prefix + "code", e.code)
    let u = e.userInfo[NSUnderlyingErrorKey] as? NSError
    r.record(prefix + "underlying_domain", u?.domain)
    r.record(prefix + "underlying_code", u?.code)
}

func probe_Foundation_ValueClasses_f9_complete_file_protection_until_first_user_authentication(_ r: Recorder) {
    let dir = freshDir("nashi_probe_ValueClasses_f9_complete_file_protection_until_first_user_authentication")
      let path = inside(dir, "f")
      var thrown: Error? = nil
      do {
          try nsd([1, 2, 3]).write(toFile: path, options: .completeFileProtectionUntilFirstUserAuthentication)
      } catch {
          thrown = error
      }
      recordError(r, "", thrown)
      r.record("bytes", NSData(contentsOfFile: path).map { bytes($0) })

    try? FileManager.default.removeItem(atPath: dir)
}
