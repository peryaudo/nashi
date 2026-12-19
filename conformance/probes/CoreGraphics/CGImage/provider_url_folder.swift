// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_provider_url_folder(_ r: Recorder) {
    let manager = FileManager.default
    let folder = manager.temporaryDirectory.appendingPathComponent("nashi-cgimage-provider-url-folder")
    try! manager.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: folder) }
    let file = folder.appendingPathComponent("bytes")

    let target = folder
    let provider = CGDataProvider(url: target as CFURL)
    r.record("exists", provider != nil)
    r.record("infoNil", provider?.info == nil)

    r.record("bytes", provider?.data.map { Array($0 as Data) })
}
