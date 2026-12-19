// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_provider_filename_rewrite(_ r: Recorder) {
    let manager = FileManager.default
    let folder = manager.temporaryDirectory.appendingPathComponent("nashi-cgimage-provider-filename-rewrite")
    try! manager.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: folder) }
    let file = folder.appendingPathComponent("bytes")
    try! Data([UInt8(5), 13, 27]).write(to: file)
    let target = file
    let provider = target.path.withCString { CGDataProvider(filename: $0) }
    r.record("exists", provider != nil)
    r.record("infoNil", provider?.info == nil)
    try! Data([UInt8(83), 92]).write(to: file)
    r.record("bytes", provider?.data.map { Array($0 as Data) })
}
