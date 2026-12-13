// SPDX-License-Identifier: Apache-2.0
// U11: whether the hour and minute of the stamp are those of UTC or of the process's local
// zone, set here to Pacific/Marquesas (UTC-09:30); no digit of the time is recorded.
import Foundation
import ProbeKit

// The bytes written to descriptor 2 while body runs, read back from an unnamed temporary file.
private func standardError(during body: () -> Void) -> String? {
    guard let file = tmpfile() else { return nil }
    defer { fclose(file) }
    let saved = dup(2)
    guard saved >= 0 else { return nil }
    defer { close(saved) }
    guard dup2(fileno(file), 2) >= 0 else { return nil }
    body()
    dup2(saved, 2)
    lseek(fileno(file), 0, SEEK_SET)
    var bytes: [UInt8] = []
    var chunk = [UInt8](repeating: 0, count: 1024)
    while true {
        let count = read(fileno(file), &chunk, chunk.count)
        if count <= 0 { break }
        bytes += chunk[0..<count]
    }
    return String(decoding: bytes, as: UTF8.self)
}

// Makes libc and, on Darwin, Foundation's cached system zone follow the TZ variable.
private func applyEnvironmentZone() {
    tzset()
    #if canImport(Darwin)
    NSTimeZone.resetSystemTimeZone()
    #endif
}

func probe_Foundation_NSLog_u11_stamp_zone_logv(_ r: Recorder) {
    let previous = getenv("TZ").map { String(cString: $0) }
    setenv("TZ", "Pacific/Marquesas", 1)
    applyEnvironmentZone()
    defer {
        if let previous { setenv("TZ", previous, 1) } else { unsetenv("TZ") }
        applyEnvironmentZone()
    }
    let offset = -34_200
    let before = Date()
    var seconds = time_t(before.timeIntervalSince1970)
    var parts = tm()
    localtime_r(&seconds, &parts)
    var applied = Int(parts.tm_gmtoff) == offset
    #if canImport(Darwin)
    applied = applied && NSTimeZone.system.secondsFromGMT(for: before) == offset
    #endif
    r.record("zone_applied", applied)

    let captured = standardError(during: {
        withVaList([Int32(11)]) { NSLogv("zone-logv %d", $0) }
    })
    let after = Date()
    guard let text = captured, text.contains("zone-logv 11") else {
        r.record("capture", false)
        return
    }
    // Characters 11 to 15 of the date-time shape are "HH:mm".
    let clock = text.dropFirst(11).prefix(5).split(separator: ":").compactMap { Int($0) }
    guard clock.count == 2 else {
        r.record("has_clock", false)
        return
    }
    let stamp = clock[0] * 60 + clock[1]
    // Either end of the call, so that a minute passing during it changes nothing.
    func minutes(_ date: Date, _ shift: Int) -> Int {
        (Int(date.timeIntervalSince1970.rounded(.down)) + shift) % 86_400 / 60
    }
    r.record("stamp_is_local", stamp == minutes(before, offset) || stamp == minutes(after, offset))
    r.record("stamp_is_utc", stamp == minutes(before, 0) || stamp == minutes(after, 0))
}
