// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 38.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_violet_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAmADgDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+lP2ef+Zv8A+3T/ANq183xD9j5/of8ANf8A6Qz/AM0h/wB1D/3SPpSvmz/mvCgAoA/Nev0g/wDSgCgAoA+lP2ef+Zv/AO3T/wBq183xD9j5/of81/8ApDP/ADSH/dQ/90j6Ur5s/wCa8KACgD8oP+Elvv8Anlaf98t/jX/Qf/xTO4E/6C8X/wCDKP8A8zn/AEaf8Vn/ABR/6AMv/wDBWI/+ag/4SW+/55Wn/fLf40f8UzuBP+gvF/8Agyj/APM4f8Vn/FH/AKAMv/8ABWI/+ag/4SW+/wCeVp/3y3+NH/FM7gT/AKC8X/4Mo/8AzOH/ABWf8Uf+gDL/APwViP8A5qP0g/4J9eBtJ+Kv/C3P+EhuNRs/sH9l+T9idU3eZ9q3bt6tn/VrjGOp61/jT+1w4Gwngf8A6v8A+qcpV/7Q+t+0+sNTt7D6tycnslRtf20ubm5r2ja1nfyc04ir/St5f+IiJYX+x7+x+pXp831r+J7X27xN7fVocnLyWvPm5rrl/SD/AIZo8Cf9Bbxb/wB/4f8A41X+NP8AxN/xL/z4of8AgNT/AOWnk/8AFKPw7/6Dcb/4Mof/ADMH/DNHgT/oLeLf+/8AD/8AGqP+Jv8AiX/nxQ/8Bqf/AC0P+KUfh3/0G43/AMGUP/mYP+GaPAn/AEFvFv8A3/h/+NUf8Tf8S/8APih/4DU/+Wh/xSj8O/8AoNxv/gyh/wDMx/M9X/oen+W4UAFAH66f8Erv+a7f9wX/ANva/wCYv/SOf+aN/wC6j/7on+oH7N3/AJnP/ct/7nP10r/mLP8AUAKACgD+Rev/AE6D/l/CgAoA/XT/AIJXf812/wC4L/7e1/zF/wCkc/8ANG/91H/3RP8AUD9m7/zOf+5b/wBzn66V/wAxZ/qAFABQB//Z")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    func observe(_ image: CGImage?, _ label: String) {
        guard let image else { r.record(label, nil); return }
        let w = image.width
        let h = image.height
        r.record(label + "_layout", [w, h, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_space", image.colorSpace.flatMap { $0.name }.map { String(describing: $0) })
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4)]
        if let bytes = image.dataProvider?.data {
            let length = CFDataGetLength(bytes)
            if let base = CFDataGetBytePtr(bytes) {
                var samples: [[UInt8]] = []
                for (x, y) in points {
                    let first = y * image.bytesPerRow + x * image.bitsPerPixel / 8
                    let count = max(1, (image.bitsPerPixel + 7) / 8)
                    if first >= 0 && first + count <= length {
                        samples.append(Array(UnsafeBufferPointer(start: base + first, count: count)))
                    }
                }
                r.record(label + "_provider", samples)
            }
        }
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let memory = context.data else { return }
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = memory.assumingMemoryBound(to: UInt8.self)
        r.record(label + "_drawn", points.map { x, y in
            (0..<4).map { Double(bytes[y*w*4+x*4+$0])/255 }
        }, as: .sample)
    }
    observe(CGImageSourceCreateImageAtIndex(source, 0, nil), "image")
}
