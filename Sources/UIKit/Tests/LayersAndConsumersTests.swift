// SPDX-License-Identifier: Apache-2.0
// CGLayer and CGDataConsumer on the Nashi target (docs/spec/CoreGraphics/LayersAndConsumers.md): the
// inputs that no probe gives.
import XCTest

private let consumerProgram = #"""
    import Foundation
    import CoreGraphics
    import Glibc

    let context = CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    for side in [CGFloat.nan, .infinity, -.infinity, 1e300] {
        print("layer", CGLayer(context, size: CGSize(width: side, height: 8), auxiliaryInfo: nil) == nil,
              CGLayer(context, size: CGSize(width: 8, height: side), auxiliaryInfo: nil) == nil)
    }
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-consumer-\(getpid())")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let pipe = folder.appendingPathComponent("pipe")
    guard mkfifo(pipe.path, 0o600) == 0 else { fatalError("mkfifo") }
    print("directory", CGDataConsumer(url: folder as CFURL) == nil)
    print("fifo", CGDataConsumer(url: pipe as CFURL) == nil)
    try FileManager.default.removeItem(at: folder)
    """#

final class LayersAndConsumersTests: XCTestCase {
    func testSizesAndFilesThatMakeNothing() throws {
        let build = try ModuleBuild.made()
        let compiled = try build.compile(consumerProgram, name: "layers-and-consumers", with: build.below)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.errors, "")
        XCTAssertTrue(ran.status == 0 && !ran.signalled, "status \(ran.status)")
        XCTAssertEqual(ran.output, String(repeating: "layer true true\n", count: 4) + "directory true\nfifo true\n")
    }
}
