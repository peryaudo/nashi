// SPDX-License-Identifier: Apache-2.0
// The keyed values written by a nonadaptive binary MB formatter.
import Foundation
import ProbeKit

private final class Enc: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ value: Int, forKey key: String) { log.append("Int \(key) \(value)") }
    override func encode(_ value: Int32, forKey key: String) { log.append("Int32 \(key) \(value)") }
    override func encode(_ value: Int64, forKey key: String) { log.append("Int64 \(key) \(value)") }
    override func encode(_ value: Bool, forKey key: String) { log.append("Bool \(key) \(value)") }
    override func encode(_ object: Any?, forKey key: String) { log.append("object \(key)") }
}

func probe_Foundation_ByteCountFormatter_coder_encode_keyed_binary_mb(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useMB
    f.isAdaptive = false
    let coder = Enc()
    f.encode(with: coder)
    r.record("log", coder.log.sorted())
}
