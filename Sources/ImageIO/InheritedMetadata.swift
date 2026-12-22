// SPDX-License-Identifier: Apache-2.0
// What an image added from a source takes over from the source's file
// (docs/spec/ImageIO/ImageDestination.md, U17 and U18).
import Foundation
internal import NashiRuntime

/// The properties of a source's image in the keys the destination writes.
struct SourceMetadata {
    var properties: [AnyHashable: Any] = [:]
    /// The file states a TIFF resolution of its own.
    var hasTIFFResolution = false

    private var tiff: [AnyHashable: Any] = [:]
    private var text: [AnyHashable: Any] = [:]
    private var headerDPI: (x: Double, y: Double)?

    /// Traps for a file that says something the destination cannot carry over: any file but a still
    /// PNG or a JPEG, as none of what another says is read.
    init(_ data: Data) {
        let bytes = [UInt8](data)
        if bytes.starts(with: [137, 80, 78, 71]) {
            readPNG(bytes)
        } else if bytes.starts(with: [0xff, 0xd8]) {
            readJPEG(bytes)
        } else {
            refuse()
        }
        var dpi = headerDPI
        if let x = tiff[kCGImagePropertyTIFFXResolution] as? Double,
           let y = tiff[kCGImagePropertyTIFFYResolution] as? Double {
            hasTIFFResolution = true
            switch tiff[kCGImagePropertyTIFFResolutionUnit] as? Int ?? 2 {
            case 2: dpi = (x, y)
            case 3: dpi = (x * 2.54, y * 2.54)
            default: dpi = nil
            }
        }
        if let dpi {
            properties[kCGImagePropertyDPIWidth] = dpi.x
            properties[kCGImagePropertyDPIHeight] = dpi.y
        }
        if let orientation = tiff[kCGImagePropertyTIFFOrientation] {
            properties[kCGImagePropertyOrientation] = orientation
        }
        if !tiff.isEmpty { properties[kCGImagePropertyTIFFDictionary] = tiff }
        if !text.isEmpty { properties[kCGImagePropertyPNGDictionary] = text }
    }

    /// The source's properties as `options` add to them, change them and remove from them.
    /// `separateResolution`: the TIFF resolution does not follow the DPI values (JPEG to JPEG).
    func merged(with options: [AnyHashable: Any], separateResolution: Bool) -> [AnyHashable: Any] {
        var result = properties
        var options = options
        if !separateResolution {
            if var nested = options[kCGImagePropertyTIFFDictionary] as? [AnyHashable: Any] {
                nested[kCGImagePropertyTIFFXResolution] = nil
                nested[kCGImagePropertyTIFFYResolution] = nil
                options[kCGImagePropertyTIFFDictionary] = nested
            }
            if var inherited = result[kCGImagePropertyTIFFDictionary] as? [AnyHashable: Any], hasTIFFResolution {
                for (dpi, resolution) in [(kCGImagePropertyDPIWidth, kCGImagePropertyTIFFXResolution),
                                          (kCGImagePropertyDPIHeight, kCGImagePropertyTIFFYResolution)] {
                    if let value = options[dpi], !(value is NSNull) { inherited[resolution] = value }
                }
                result[kCGImagePropertyTIFFDictionary] = inherited
            }
        }
        // The PNG texts that IPTC records hold too stay as the source has them (`png_to_png_override`).
        let recorded: [AnyHashable] = [kCGImagePropertyPNGTitle, kCGImagePropertyPNGAuthor,
                                       kCGImagePropertyPNGCopyright, kCGImagePropertyPNGDescription]
        for (key, value) in options {
            let isPNG = key == AnyHashable(kCGImagePropertyPNGDictionary)
            if value is NSNull {
                // Of the PNG dictionary a null removes the calibration alone (`png_to_png_remove`).
                if !isPNG {
                    result[key] = nil
                } else if var inherited = result[key] as? [AnyHashable: Any] {
                    inherited[kCGImagePropertyPNGGamma] = nil
                    inherited[kCGImagePropertyPNGChromaticities] = nil
                    result[key] = inherited
                }
            } else if let nested = value as? [AnyHashable: Any], var inherited = result[key] as? [AnyHashable: Any] {
                for (name, entry) in nested where !(isPNG && recorded.contains(name) && inherited[name] != nil) {
                    inherited[name] = entry is NSNull ? nil : entry
                }
                result[key] = inherited
            } else {
                result[key] = value
            }
        }
        return result
    }

    private func refuse() -> Never { nashiUnimplemented("CGImageDestinationAddImageFromSource") }

    private mutating func readPNG(_ bytes: [UInt8]) {
        var offset = 8
        var gamma: [UInt8]?, chromaticities: [UInt8]?
        var standard = false
        while offset + 12 <= bytes.count {
            let length = (0..<4).reduce(0) { $0 << 8 | Int(bytes[offset + $1]) }
            if length > bytes.count - offset - 12 { break }
            let body = Array(bytes[(offset + 8)..<(offset + 8 + length)])
            switch String(decoding: bytes[(offset + 4)..<(offset + 8)], as: UTF8.self) {
            case "eXIf": readTIFF(body)
            case "pHYs" where body.count == 9:
                let x = (0..<4).reduce(0) { $0 << 8 | Int(body[$1]) }
                let y = (4..<8).reduce(0) { $0 << 8 | Int(body[$1]) }
                if body[8] == 1 {
                    // A whole number of dots per inch is stored as the nearest number per meter.
                    func perInch(_ value: Int) -> Double {
                        let dpi = Double(value) * 0.0254
                        return abs(dpi - dpi.rounded()) <= 0.0127 ? dpi.rounded() : dpi
                    }
                    headerDPI = (perInch(x), perInch(y))
                } else if x != y {
                    refuse()
                }
            case "tEXt":
                guard let end = body.firstIndex(of: 0) else { refuse() }
                add(latin1(body[..<end]), latin1(body[(end + 1)...]))
            case "iTXt":
                let parts = body.split(separator: 0, maxSplits: 1, omittingEmptySubsequences: false)
                guard parts.count == 2, parts[1].count >= 2, parts[1].first == 0 else { refuse() }
                let rest = parts[1].dropFirst(2).split(separator: 0, maxSplits: 2, omittingEmptySubsequences: false)
                guard rest.count == 3 else { refuse() }
                add(latin1(parts[0]), String(decoding: rest[2], as: UTF8.self))
            // Animation chunks, whose frame delays are not carried over.
            case "zTXt", "acTL", "fcTL": refuse()
            case "gAMA": gamma = body
            case "cHRM": chromaticities = body
            case "sRGB": standard = true
            default: break
            }
            offset += length + 12
        }
        // The sRGB calibration goes on as its gamma and chromaticities, without the chunk that names
        // it (`png_to_png_nil`); any other calibration would need the pixels converted.
        let srgbGamma = [45455].flatMap(word), srgbChromaticities =
            [31270, 32900, 64000, 33000, 30000, 60000, 15000, 6000].flatMap(word)
        if !standard {
            guard gamma == nil || gamma == srgbGamma,
                  chromaticities == nil || chromaticities == srgbChromaticities else { refuse() }
        }
        let gray = bytes.count > 25 && (bytes[25] == 0 || bytes[25] == 4)
        if !gray && (standard || gamma != nil || chromaticities != nil) {
            text[kCGImagePropertyPNGGamma] = 0.45455
            text[kCGImagePropertyPNGChromaticities] = [0.3127, 0.329, 0.64, 0.33, 0.3, 0.6, 0.15, 0.06]
        }
    }

    private func word(_ value: Int) -> [UInt8] {
        (0..<4).reversed().map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) }
    }

    private func latin1(_ bytes: ArraySlice<UInt8>) -> String {
        String(String.UnicodeScalarView(bytes.map { Unicode.Scalar($0) }))
    }

    private mutating func add(_ key: String, _ value: String) {
        switch key {
        case "Title", "Description", "Author", "Copyright", "Software", "Disclaimer", "Warning", "Comment":
            text[key] = value
        // Times are not written (U22).
        case "Creation Time": break
        default: refuse()
        }
    }

    private mutating func readJPEG(_ bytes: [UInt8]) {
        var offset = 2
        var aspect: (Int, Int)?
        while offset + 4 <= bytes.count && bytes[offset] == 0xff {
            let marker = bytes[offset + 1]
            if marker == 0xda || marker == 0xd9 { break }
            let length = Int(bytes[offset + 2]) << 8 | Int(bytes[offset + 3])
            guard length >= 2, length <= bytes.count - offset - 2 else { break }
            let body = Array(bytes[(offset + 4)..<(offset + 2 + length)])
            switch marker {
            case 0xe0 where body.count >= 12 && body.starts(with: "JFIF\0".utf8):
                let x = Int(body[8]) << 8 | Int(body[9]), y = Int(body[10]) << 8 | Int(body[11])
                switch body[7] {
                case 1: headerDPI = (Double(x), Double(y))
                case 2: headerDPI = (Double(x) * 2.54, Double(y) * 2.54)
                default: aspect = (x, y)
                }
            case 0xc2: properties[kCGImagePropertyJFIFDictionary] = [kCGImagePropertyJFIFIsProgressive: true]
            case 0xe1:
                guard body.starts(with: "Exif\0\0".utf8) else { refuse() }
                readTIFF(Array(body.dropFirst(6)))
            case 0xed:
                guard let records = app13Records(body) else { refuse() }
                readIPTC(records)
            case 0xfe: refuse()
            default: break
            }
            offset += 2 + length
        }
        // Beside a TIFF resolution the densities of unit 0 repeat it; alone they must be square.
        if let aspect, tiff[kCGImagePropertyTIFFXResolution] == nil,
           !(aspect.0 == aspect.1 && (aspect.0 == 72 || aspect.0 == 1)) {
            refuse()
        }
    }

    private mutating func readIPTC(_ records: [UInt8]) {
        guard let datasets = iimDatasets(records) else { refuse() }
        for (record, dataset, bytes) in datasets {
            let value = String(decoding: bytes, as: UTF8.self)
            switch (record, dataset) {
            case (1, 90), (2, 0): break
            case (2, 5): text[kCGImagePropertyPNGTitle] = value
            case (2, 80): text[kCGImagePropertyPNGAuthor] = value
            case (2, 116): text[kCGImagePropertyPNGCopyright] = value
            case (2, 120): text[kCGImagePropertyPNGDescription] = value
            default: refuse()
            }
        }
    }

    private mutating func readTIFF(_ block: [UInt8]) {
        guard block.count >= 8, block[0] == block[1], block[0] == 0x49 || block[0] == 0x4d else { refuse() }
        let little = block[0] == 0x49
        func number(_ offset: Int, _ count: Int) -> Int {
            guard offset >= 0, offset <= block.count - count else { refuse() }
            return (0..<count).reduce(0) { $0 << 8 | Int(block[offset + (little ? count - 1 - $1 : $1)]) }
        }
        func entries(_ start: Int, _ visit: (_ tag: Int, _ value: Int, _ count: Int, _ type: Int) -> Void) {
            for index in 0..<number(start, 2) {
                let entry = start + 2 + 12 * index
                let type = number(entry + 2, 2), count = number(entry + 4, 4)
                let unit: Int
                switch type {
                case 1, 2, 7: unit = 1
                case 3: unit = 2
                case 4: unit = 4
                case 5: unit = 8
                default: refuse()
                }
                guard count <= block.count else { refuse() }
                let value = unit * count <= 4 ? entry + 8 : number(entry + 8, 4)
                guard value >= 0, value <= block.count - unit * count else { refuse() }
                visit(number(entry, 2), value, count, type)
            }
        }
        func string(_ value: Int, _ count: Int) -> String {
            String(decoding: block[value..<(value + count)].prefix { $0 != 0 }, as: UTF8.self)
        }
        func rational(_ value: Int) -> Double? {
            let denominator = number(value + 4, 4)
            return denominator == 0 ? nil : Double(number(value, 4)) / Double(denominator)
        }
        var privateDirectory: Int?
        entries(number(4, 4)) { tag, value, count, type in
            switch (tag, type) {
            case (0x112, 3): tiff[kCGImagePropertyTIFFOrientation] = number(value, 2)
            case (0x11a, 5): tiff[kCGImagePropertyTIFFXResolution] = rational(value)
            case (0x11b, 5): tiff[kCGImagePropertyTIFFYResolution] = rational(value)
            case (0x128, 3): tiff[kCGImagePropertyTIFFResolutionUnit] = number(value, 2)
            case (0x13b, 2): text[kCGImagePropertyPNGAuthor] = string(value, count)
            case (0x8298, 2): text[kCGImagePropertyPNGCopyright] = string(value, count)
            case (0x83bb, 7): readIPTC(Array(block[value..<(value + count)]))
            case (0x8769, 4): privateDirectory = number(value, 4)
            default: refuse()
            }
        }
        guard let privateDirectory else { return }
        entries(privateDirectory) { tag, value, count, _ in
            switch tag {
            case 0x9286:
                guard count >= 8 else { refuse() }
                let code = block[value..<(value + 8)]
                if code.elementsEqual("ASCII\0\0\0".utf8) {
                    text[kCGImagePropertyPNGComment] = string(value + 8, count - 8)
                } else if code.elementsEqual("UNICODE\0".utf8) {
                    let units = stride(from: value + 8, to: value + count - 1, by: 2).map { UInt16(number($0, 2)) }
                    text[kCGImagePropertyPNGComment] = String(decoding: units, as: UTF16.self)
                } else {
                    refuse()
                }
            // The version, the color space and the dimensions follow from the written file.
            case 0x9000, 0xa001, 0xa002, 0xa003: break
            default: refuse()
            }
        }
    }
}
