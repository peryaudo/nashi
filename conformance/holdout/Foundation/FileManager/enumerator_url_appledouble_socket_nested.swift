// SPDX-License-Identifier: Apache-2.0
// U31: URL enumeration of Unix domain sockets with AppleDouble-style names.
import Foundation
import ProbeKit
#if canImport(Darwin)
import Darwin
private let streamType = SOCK_STREAM
#else
import Glibc
private let streamType = Int32(SOCK_STREAM.rawValue)
#endif

nonisolated(unsafe) private let fm = FileManager.default

// Binds a socket file at `name`, relative to the current directory: `sun_path` is too
// short for a path below the temporary directory.
private func makeSocket(_ name: String) -> Bool {
    let fd = socket(AF_UNIX, streamType, 0)
    if fd < 0 { return false }
    defer { _ = close(fd) }
    var address = sockaddr_un()
    address.sun_family = sa_family_t(AF_UNIX)
    withUnsafeMutableBytes(of: &address.sun_path) { $0.copyBytes(from: Array(name.utf8)) }
    return withUnsafePointer(to: &address) {
        $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
            bind(fd, $0, socklen_t(MemoryLayout<sockaddr_un>.size)) == 0
        }
    }
}

private func relativeNames(_ urls: [URL]) -> [String] {
    urls.compactMap { url -> String? in
        let parts = url.pathComponents
        guard let start = parts.lastIndex(of: "t") else { return nil }
        return parts[(start + 1)...].joined(separator: "/")
    }.sorted()
}

func probe_Foundation_FileManager_enumerator_url_appledouble_socket_nested(_ r: Recorder) {
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_appledouble_socket_nested"
    let previous = fm.currentDirectoryPath
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base + "/t/box", withIntermediateDirectories: true, attributes: nil)
    defer {
        _ = fm.changeCurrentDirectoryPath(previous)
        try? fm.removeItem(atPath: base)
    }
    _ = fm.createFile(atPath: base + "/t/box/note", contents: Data("x".utf8), attributes: nil)
    _ = fm.changeCurrentDirectoryPath(base + "/t")
    r.record("made", ["box/._note", "box/._alone", "box/port", "._box"].map { makeSocket($0) })
    _ = fm.changeCurrentDirectoryPath(previous)

    let root = URL(fileURLWithPath: base + "/t")
    let en = fm.enumerator(at: root, includingPropertiesForKeys: nil, options: [], errorHandler: nil)
    var walked: [URL] = []
    while let url = en?.nextObject() as? URL { walked.append(url) }
    r.record("walk", relativeNames(walked))
    for (key, directory) in [("shallow", root), ("shallow_sub", root.appendingPathComponent("box"))] {
        let urls = (try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil, options: [])) ?? []
        r.record(key, relativeNames(urls))
    }
}
